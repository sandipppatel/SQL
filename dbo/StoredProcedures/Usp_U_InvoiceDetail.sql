CREATE PROCEDURE [Usp_U_InvoiceDetail]
-- =============================================
-- Author		: Sandip Patel & Shailesh Desai
-- Create date	: 19-04-2019
-- Description	: Update InvoiceDetail Records
-- Parameters	: Exec [Usp_U_InvoiceDetail]  128083
-- =============================================
@QBTimesheetWorkedHoursID INT = 0,
@ClientID                 INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
		   BEGIN TRANSACTION 
             DECLARE @InvID INT= 0;
             IF EXISTS
             (
                 SELECT 1
                 FROM InvoiceDetail ID WITH (NOLOCK)
                      CROSS APPLY DBO.Split(ID.QBTimesheetWorkedHoursID, ',') X
                 WHERE X.Data = @QBTimesheetWorkedHoursID
             )
                 BEGIN
                     -----------  For Invoice Detail Update 
                     DECLARE @InvDtlID INT= 0, @Quantity DECIMAL(8, 2)= 0.00;
                     SELECT @InvID = InvoiceMasterID,
                            @InvDtlID = InvoiceDetailID
                     FROM InvoiceDetail ID WITH (NOLOCK)
                          CROSS APPLY DBO.Split(ID.QBTimesheetWorkedHoursID, ',') X
                     WHERE X.Data = @QBTimesheetWorkedHoursID;

                     SELECT @Quantity = CAST(QBTHoursWorked AS DECIMAL(8, 2))
                     FROM QBTimesheetWorkedHours WITH (NOLOCK)
                     WHERE QBTimesheetWorkedHoursID = @QBTimesheetWorkedHoursID;

                     UPDATE DBO.InvoiceDetail 
                       SET
                           [Quantity] = @Quantity,
                           [Amount] = @Quantity * RatePerUnit
                     WHERE [InvoiceMasterID] = @InvID
                           AND @InvDtlID = InvoiceDetailID;
                 END;
             ELSE
                 BEGIN
                     -----------  For Inserting to Invoice  Detail 

                     DECLARE @QTSID INT= 0, @QBTWHID INT= 0, @RatePUnit DECIMAL(8, 2)= 0.00, @QBTPayRollTypeID INT  = 0;

                     SELECT @QTSID = QBTimesheetID, @QBTPayRollTypeID = QBTPayRollTypeID
                     FROM QBTimesheetWorkedHours WITH (NOLOCK)
                     WHERE QBTimesheetWorkedHoursID = @QBTimesheetWorkedHoursID;

                     SELECT TOP 1 @InvID = InvoiceMasterID 
                                  --@RatePUnit = RatePerUnit
                     FROM InvoiceDetail ID WITH (NOLOCK)
                          CROSS APPLY DBO.Split(ID.QBTimesheetWorkedHoursID, ',') X
                     WHERE X.Data IN
                     (
                         SELECT QBTimesheetWorkedHoursID
                         FROM QBTimesheetWorkedHours WITH(NOLOCK) 
                         WHERE QBTimesheetID = @QTSID
                     );

				 Select @RatePUnit = EffectiveBillRate  from CandidateEffectiveBillRate  WITH(NOLOCK) 
				 Where EmploymentMasterID in ( SELECT  EmploymentMasterID FROM QBTimesheet WITH(NOLOCK) Where QBTimesheetID = @QTSID)
				 and QBTPayRollTypeID = @QBTPayRollTypeID


                     INSERT INTO DBO.InvoiceDetail
                     ([InvoiceMasterID],
                      [ServicedDate],
                      [Quantity],
                      [ItemDescription],
                      [RatePerUnit],
                      [Amount],
                      [QBTimesheetWorkedHoursID]
                     )
                            SELECT @InvID,
                                   QBTDated,
                                   QBTHoursWorked,
                                   QBTNotes,
                                   @RatePUnit,
                                   QBTHoursWorked * @RatePUnit,
                                   QBTimesheetWorkedHoursID
                            FROM QBTimesheetWorkedHours WITH(NOLOCK) 
                            WHERE QBTimesheetWorkedHoursID = @QBTimesheetWorkedHoursID;
					   
				SET @InvDtlID = IDENT_CURRENT('InvoiceDetail')

				IF @InvDtlID > 0 
				    BEGIN
						  INSERT INTO [dbo].[AdjustmentMaster]
								([InvoiceDetailID]
								,[EmploymentMasterID]
								,[QBTPayRollTypeID])
						  SElECT @InvDtlID
								,(SELECT TOP 1 EmploymentMasterID FROM QBTimesheet WITH(NOLOCK) Where QBTimesheetID = @QTSID ) 
								,@QBTPayRollTypeID  
				    END

                 END;
             IF @InvID > 0
                 BEGIN
                     DECLARE @TotalAmt DECIMAL(8, 2)= 0.00;
                     SELECT @TotalAmt = SUM([Amount])
                     FROM InvoiceDetail WITH(NOLOCK) 
                     WHERE InvoiceMasterID = @InvID;

                     DECLARE @DiscountAmt DECIMAL(8, 2), @IsPreApplied BIT;
                     SELECT @DiscountAmt = (@TotalAmt * DiscountPercentage) / 100, --TotalAmt % DiscountPercentage
                            @IsPreApplied = IsPreApplied
                     FROM ClientInvoiceConfigMaster WITH(NOLOCK) 
                     WHERE ClientID = @ClientID;

                     UPDATE InvoiceMaster
                       SET TotalNetAmount = @TotalAmt,
                           BalanceDue = CASE
                                            WHEN @IsPreApplied = 1
                                            THEN @TotalAmt
                                            ELSE @TotalAmt - @DiscountAmt
                                        END,
                           DiscountAmt = CASE
                                            WHEN @IsPreApplied = 1
                                            THEN 0
                                            ELSE @DiscountAmt
                                        END
                     WHERE InvoiceMasterID = @InvID;

                 END;
		   COMMIT TRANSACTION

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
		  IF @@TRANCOUNT > 0
			 BEGIN
				ROLLBACK TRANSACTION
			 END
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

