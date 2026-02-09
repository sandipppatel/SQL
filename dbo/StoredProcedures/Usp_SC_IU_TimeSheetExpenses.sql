


CREATE PROCEDURE  [Usp_SC_IU_TimeSheetExpenses]
-- =============================================
-- Author		: Sunil Patel
-- Create date	: 15th Dec 2022
-- Description	: Insert or update Timesheet Expense By Candidate
-- Parameters	: Exec [Usp_SC_IU_TimeSheetExpenses] 
-- =============================================
@TimesheetID INT=0,
@ExpenseMasterID INT=0,
@ClientID INT=0,
@CandidateID INT=0,
@RequirementID INT=0,
@UserID INT=0,
@TotalExpense DECIMAL=0,
@TimeSheetExpenseTVP TT_SC_TimeSheetExpense READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 DECLARE @ID INT= NULL;
			 DECLARE @SPClientID INT=0
			 SELECT @SPClientID=FSCM.ClientID FROM FinanceSourceProsClientMapping FSCM WITH(NOLOCK) 
			 Inner Join FinanceClientMaster FCM WITH(NOLOCK) 
				ON FCM.FinanceClientID = FSCM.FinanceClientID
				WHERE FCM.FinanceClientID = @ClientID

             IF NOT EXISTS
             (
                 SELECT 1
                 FROM ExpenseMaster WITH (NOLOCK)
                 WHERE ClientID = @SPClientID 
                       AND CandidateID =@CandidateID
                       AND RequirementID = @RequirementID
             )
                 BEGIN
                     INSERT INTO dbo.ExpenseMaster
						 (
						  ClientID,
						  CandidateID,
						  RequirementID,                    
						  CreateDate,
						  TotalExpense,
						  QBTimesheetID
						 )
                     VALUES
						 (@SPClientID,
						  @CandidateID,
						  @RequirementID,                     
						  GETDATE(),
						  @TotalExpense,
						  @TimesheetID
						 );
                     SET @ID = IDENT_CURRENT('ExpenseMaster');
                    
				END;
			ELSE
				BEGIN
				   UPDATE dbo.ExpenseMaster
                       SET
                           CandidateID = @CandidateID,
                           ClientID = @SPClientID,
                           --ModifiedBy = @UserID,
                           ModifiedDate = GETDATE(),
                           RequirementID = @RequirementID,
						   TotalExpense = @TotalExpense
                     WHERE ExpenseMasterID = @ExpenseMasterID

					 SELECT @ID = @ExpenseMasterID	
				END;    
                    
             IF @ID <> 0 AND @ID IS NOT NULL 
                 BEGIN
					 DECLARE @MyTableVar TABLE(ID  int  not null  identity(1,1),ExpenseDetailID INT);
				     UPDATE dbo.ExpenseDetail
                       SET
                           ExpenseTypeID = tvp.ExpenseTypeID,
						   ExpenseDateFrom =  tvp.ExpenseDateFrom,
						   ExpenseDateTo = tvp.ExpenseDateTo,
                           Comment = tvp.Comment,
                           Amount = tvp.Amount,                          
						   CurrencyID = tvp.CurrencyID
					 OUTPUT INSERTED.ExpenseDetailID
					 INTO @MyTableVar
                     FROM ExpenseDetail t  
					 INNER JOIN @TimeSheetExpenseTVP tvp 
						ON tvp.ExpenseDetailID = t.ExpenseDetailID
					
					 INSERT INTO dbo.ExpenseDetail
						 (
						  ExpenseTypeID,
						  ExpenseMasterID,
						  ExpenseDateFrom,
						  ExpenseDateTo,
						  Amount,
						  Comment,
						  CurrencyID,
						  IsActive					 
						 )
					OUTPUT INSERTED.ExpenseDetailID
					INTO @MyTableVar
                    SELECT 
							ExpenseTypeID,
							@ID,
                            ExpenseDateFrom,
                            ExpenseDateTo,
                            Amount,
                            Comment,
                            CurrencyID,
                            1
                    FROM @TimeSheetExpenseTVP tvp
					WHERE NOT EXISTS
					   (
						 SELECT 1
						 FROM dbo.ExpenseDetail InnerTable
						 WHERE tvp.ExpenseDetailID = InnerTable.ExpenseDetailID
					   )

					DECLARE  @min INT = 1 
					DECLARE @ExpenseDetailID INT = NULL;
					WHILE(@min <= (SELECT COUNT(0) FROM @MyTableVar))
						BEGIN

							SET @ExpenseDetailID = (SELECT ExpenseDetailID FROM @MyTableVar WHERE ID = @min)


							 INSERT INTO [dbo].ExpenseFileAttachement
							  (
								ExpenseDetailID
								,AttachmentFileName
								,AttachmentFileType
								,AttachmentFileExtension
								,AttachmentFileContent
								,IsActive
								)
							SELECT 
								@ExpenseDetailID
								,AttachmentFileName
								,AttachmentFileType
								,AttachmentFileExtension
								,CAST(AttachmentFileContent AS VARBINARY(MAX))
								,1
								FROM @TimeSheetExpenseTVP tvp
								WHERE NOT EXISTS
							   (
								 SELECT 1
								 FROM dbo.ExpenseFileAttachement InnerTable
								 WHERE tvp.ExpenseDetailID = InnerTable.ExpenseDetailID 
							   )
							   AND tvp.AttachementID = @min

							SET @min = @min+1;
						END

				    UPDATE dbo.ExpenseFileAttachement
                       SET
                           AttachmentFileName = tvp.AttachmentFileName,
						   AttachmentFileType =  tvp.AttachmentFileType,
						   AttachmentFileExtension = tvp.AttachmentFileExtension,
                           AttachmentFileContent = CAST(tvp.AttachmentFileContent AS VARBINARY(MAX))
                          
                     FROM ExpenseFileAttachement t  
					 INNER JOIN @TimeSheetExpenseTVP tvp ON tvp.ExpenseDetailID = t.ExpenseDetailID AND tvp.AttachementID = t.AttachementID
                     WHERE  isnull(tvp.AttachmentFileName,'')<>'' 
                 END;
             SELECT @ID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
			 SELECT 0;
         END CATCH;
     END;

GO

