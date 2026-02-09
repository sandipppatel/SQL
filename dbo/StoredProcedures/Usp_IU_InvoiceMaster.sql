
CREATE PROCEDURE [Usp_IU_InvoiceMaster]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 27-12-2016
	-- Description	: Insert or update InvoiceMaster and InvoiceDetail 
	-- Parameters	: Exec [Usp_IU_InvoiceMaster]
	--                Updated on 18-01-2017 For Insert EmployeeName And PayrollType in InvoiceDetail Table
	--				  Updated on 12-09-2017 For Insert Discount Per and Discount Type Shailesh Desai
	-- =============================================
	@InvoiceMasterID INT = 0
	,@InvoiceNo	VARCHAR(20) = 0
	,@InvoiceDate	DATETIME = GETDATE
	,@PONo	VARCHAR(20) = NULL
	,@ClientID	INT = 0
	,@AddressID	INT   = NULL
	,@CustomerMessage	VARCHAR(1000) = NULL
	--,@IsOnlinePayment	BIT =0  
	,@Memo	VARCHAR(500) = NULL
	,@TotalNetAmount	DECIMAL(8,2) =0 
	,@PaymetApplied	DECIMAL(8,2) =0 
	,@BalanceDue	DECIMAL(8,2) = 0
	,@CreatedAndModifiedBy	INT = 0
	,@Terms INT = NULL
	,@DiscountAmt DECIMAL(8,2) = 0
	,@DueDate	DATETIME = GETDATE
	,@DiscountPercentage DECIMAL(8,2) = 0
	,@DiscountType INT = 0
	,@InvoiceModuleTypeID INT = 0
	,@InvDetailType InvoiceDetailType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 , @IsMonthlyInvoice INT  = 0 , @PayRollTypeID INT = 0 ,@EmploymentMasterID INT = 0,@CandidateID INT = 0


		IF @AddressID = 0
		BEGIN
			SET @AddressID = NULL 
		END

		SET @IsMonthlyInvoice = (Select ISNULL(InvoiceTypeID,1) from FinanceClientMaster WITH(NOLOCK) Where FinanceClientID = @ClientID)

		 IF  @InvoiceMasterID IS NOT NULL OR @InvoiceMasterID > 0 
			BEGIN
 
			IF ( NOT EXISTS ( SELECT 1 FROM InvoiceMaster WITH (NOLOCK)
						WHERE InvoiceMasterID = @InvoiceMasterID and InvoiceNo = @InvoiceNo
						))
			BEGIN
		 
						INSERT INTO [dbo].[InvoiceMaster]
								   ([InvoiceNo]
								   ,[InvoiceDate]
								   ,[PONo]
								   ,[ClientID]
								   ,[AddressID]
								   ,[CustomerMessage]
								   --,[IsOnlinePayment]
								   ,[Memo]
								   ,[TotalNetAmount]
								   ,[PaymetApplied]
								   ,[BalanceDue]
								   ,[CreatedBy]
								   ,[CreatedDate]
								   ,Terms
								   ,DiscountAmt
								   ,DueDate
								   ,DiscountPercentage
								   ,DiscountType
								   ,InvoiceModuleTypeID)
							 VALUES
								   (@InvoiceNo
								   ,@InvoiceDate
								   ,@PONo
								   ,@ClientID
								   ,@AddressID
								   ,@CustomerMessage
								   --,@IsOnlinePayment
								   ,@Memo
								   ,@TotalNetAmount
								   ,@PaymetApplied
								   ,@BalanceDue
								   ,@CreatedAndModifiedBy
								   ,GETDATE()
								   ,@Terms
								   ,@DiscountAmt
								   ,@DueDate
								   ,@DiscountPercentage
								   ,@DiscountType
								   ,@InvoiceModuleTypeID)


				SET @ID = IDENT_CURRENT('InvoiceMaster')

			END
			ELSE
			BEGIN
				
				UPDATE [dbo].[InvoiceMaster]
				   SET [InvoiceDate] = @InvoiceDate
					  ,[PONo] = @PONo
					  ,[ClientID] = @ClientID
					  ,[AddressID] = @AddressID
					  ,[CustomerMessage] = @CustomerMessage
					  --,[IsOnlinePayment] = @IsOnlinePayment
					  ,[Memo] = @Memo
					  ,[TotalNetAmount] = @TotalNetAmount
					  ,[PaymetApplied] = @PaymetApplied
					  ,[BalanceDue] = @BalanceDue
					  ,[ModifiedBy] = @CreatedAndModifiedBy
					  ,[ModifiedDate] = GETDATE()
					  ,Terms = @Terms
					  ,DiscountAmt = @DiscountAmt
					  ,DueDate = @DueDate
					  ,DiscountPercentage = @DiscountPercentage
					  ,DiscountType = @DiscountType

				WHERE  InvoiceMasterID = @InvoiceMasterID AND [InvoiceNo] = @InvoiceNo

				SELECT @ID = @InvoiceMasterID  

			END
 
			IF(@ID <> 0)
				BEGIN
					-- tbale InvoiceDetail
					IF EXISTS (SELECT 1 FROM @InvDetailType)
						BEGIN
						DECLARE @InvDtlID int = 0, @MIN TINYINT = 1 , @MAX TINYINT = 0 
						SELECT @MAX = COUNT(1) FROM @InvDetailType
						 
							SELECT  [ServicedDate],
									[Quantity],
									[ItemDescription],
									[RatePerUnit],
									[Amount],
									[QBTimesheetWorkedHoursID],
									[EmploymentMasterID],
									[QBTPayRollTypeID],
									ROW_NUMBER() OVER(ORDER BY ServicedDate) RNo
								INTO #INVDTL
								FROM @InvDetailType

							DELETE FROM [dbo].[AdjustmentMaster] WHERE [InvoiceDetailID] IN (SELECT [InvoiceDetailID] FROM DBO.InvoiceDetail  WITH (NOLOCK) WHERE [InvoiceMasterID] = @ID)
							DELETE FROM DBO.InvoiceDetail WHERE [InvoiceMasterID] = @ID

							
						
						SET @InvDtlID = 0 
						WHILE @MIN <= @MAX 
							BEGIN

								BEGIN TRY

									BEGIN TRANSACTION

									
										INSERT INTO DBO.InvoiceDetail
											([InvoiceMasterID]
											  ,[ServicedDate]
											  ,[Quantity]
											  ,[ItemDescription]
											  ,[RatePerUnit]
											  ,[Amount]
											  ,[QBTimesheetWorkedHoursID]
											  )
										SELECT @ID, [ServicedDate]
											  ,[Quantity]
											  ,[ItemDescription]
											  ,[RatePerUnit]
											  ,[Amount]
											  ,[QBTimesheetWorkedHoursID]
										FROM #INVDTL where RNo = @MIN

										SET @InvDtlID = IDENT_CURRENT('InvoiceDetail')

										INSERT INTO [dbo].[AdjustmentMaster]
											   ([InvoiceDetailID]
											   ,[EmploymentMasterID]
											   ,[QBTPayRollTypeID])
										 SElECT @InvDtlID
											   ,EmploymentMasterID 
											   ,QBTPayRollTypeID FROM #INVDTL where RNo = @MIN

								IF @IsMonthlyInvoice = 2
									   BEGIN
										  SELECT DISTINCT
											    QBTH.QBTimesheetID INTO #QBTID
										  FROM QBTimesheetWorkedHours QBTH WITH (NOLOCK)
											  INNER JOIN dbo.Split
										  (
										  (
											 SELECT CAST(QBTimesheetWorkedHoursID AS VARCHAR(MAX))
											 FROM #INVDTL
											 WHERE RNo = @MIN
										  ), ','
										  ) X ON X.Data = QBTH.QBTimesheetWorkedHoursID;
										  UPDATE QBTimesheet
										    SET
											   IsInvoice = 1
										  WHERE QBTimesheet.QBTimesheetID IN
										  (
											 SELECT QBTimesheetID
											 FROM #QBTID
										  );

										  DROP TABLE #QBTID

									   END;

									COMMIT TRANSACTION
								END TRY
								BEGIN CATCH 
									IF @@TRANCOUNT > 0
										ROLLBACK
								    EXEC dbo.Usperrorhandling								
								END CATCH 
								SET @MIN = @MIN + 1
							END

						  IF @IsMonthlyInvoice = 1
							 BEGIN
							 UPDATE QBTimesheet SET IsInvoice = 1 
											   FROM (
											  Select Distinct QBTimesheetID from QBTimesheetWorkedHours QBTH WITH(NOLOCK) 
											  Where  QBTimesheetWorkedHoursID in (Select QBTimesheetWorkedHoursID FROM #INVDTL))
											  X Where X.QBTimesheetID = QBTimesheet.QBTimesheetID

							 END

							 SELECT @PayRollTypeID = QBTPayRollTypeID,@EmploymentMasterID = EmploymentMasterID from #INVDTL WHERE RNo = 1
							 SELECT @CandidateID = CandidateID FROM EmploymentMaster WHERE EmploymentMasterID = @EmploymentMasterID
							 
							 IF(@PayRollTypeID = 23)
							 BEGIN
								EXEC Beta_Usp_Email_Reminder_CCTTrainingInvoiceGenerated @CandidateID , 1
							 END

								--Select DISTINCT QBTH.QBTimesheetID INTO #QBTID FROM QBTimesheetWorkedHours QBTH WITH(NOLOCK)
								--							INNER JOIN dbo.Split((Select CAST(QBTimesheetWorkedHoursID as varchar(max)) from #INVDTL WHERE RNo = 1 ),',') X 
								--							ON  X.Data = QBTH.QBTimesheetWorkedHoursID
													
								--UPDATE QBTimesheet SET IsInvoice = 1
								--WHERE QBTimesheet.QBTimesheetID IN(Select QBTimesheetID From  #QBTID)


							--UPDATE QBTimesheet SET IsInvoice = 1
							--					FROM (
							--					Select DISTINCT QBTH.QBTimesheetID FROM QBTimesheetWorkedHours QBTH WITH(NOLOCK)
							--								INNER JOIN dbo.Split((Select CAST(QBTimesheetWorkedHoursID as varchar(max)) from #INVDTL),',') X 
							--								ON  X.Data = QBTH.QBTimesheetWorkedHoursID
							--						)Z Where Z.QBTimesheetID = QBTimesheet.QBTimesheetID
							
						END 


					--IF NOT EXISTS (SELECT 1 FROM InvoiceDetail where InvoiceMasterID = @ID)
					--	BEGIN
					--		INSERT INTO DBO.InvoiceDetail
					--			([InvoiceMasterID]
					--			  ,[ServicedDate]
					--			  ,[Quantity]
					--			  ,[ItemDescription]
					--			  ,[RatePerUnit]
					--			  ,[Amount]
					--			  ,[QBTimesheetWorkedHoursID]
					--			  )
					--		SELECT @ID, [ServicedDate]
					--			  ,[Quantity]
					--			  ,[ItemDescription]
					--			  ,[RatePerUnit]
					--			  ,[Amount]
					--			  ,[QBTimesheetWorkedHoursID] 
								  
					--			FROM @InvDetailType;
					--	END
				 

					  
				END
			
			END	
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

