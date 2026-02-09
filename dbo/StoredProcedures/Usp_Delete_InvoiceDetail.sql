
CREATE PROCEDURE [Usp_Delete_InvoiceDetail]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 20-05-2019
-- Description	: Delete InvoiceDetail Records
-- Parameters	: Exec [Usp_Delete_InvoiceDetail]  128083
-- =============================================
@InvoiceDetailID INT = 0
,@UserID INT = 0

AS
     BEGIN
         BEGIN TRY
           SET NOCOUNT ON;
             DECLARE @InvID INT= 0, @ClientID INT= 0,@cnt INT = 0;
             SELECT @InvID = InvoiceMasterID
             FROM InvoiceDetail
             WHERE InvoiceDetailID = @InvoiceDetailID;
             SELECT @ClientID = ClientID
             FROM InvoiceMaster
             WHERE InvoiceMasterID = @InvID;			 

			 
					IF @InvID > 0
						BEGIN
							INSERT INTO InvoiceDeleteLog(InvoiceMasterID,InvoiceDetailID,UserID,CreatedDate)
							SELECT @InvID,@InvoiceDetailID,@UserID,GETDATE()

							 DELETE FROM [dbo].[AdjustmentMaster]
							 WHERE [InvoiceDetailID] = @InvoiceDetailID;
							 DELETE FROM DBO.InvoiceDetail
							 WHERE [InvoiceDetailID] = @InvoiceDetailID;


							 SELECT @cnt = COUNT(1)
							 FROM InvoiceDetail
							 WHERE InvoiceMasterID = @InvID;

							 IF @cnt > 0
								BEGIN
									DECLARE @TotalAmt DECIMAL(8, 2)= 0.00;
									 SELECT @TotalAmt = SUM([Amount])
									 FROM InvoiceDetail WITH (NOLOCK)
									 WHERE InvoiceMasterID = @InvID;
									 DECLARE @DiscountAmt DECIMAL(8, 2), @IsPreApplied BIT;
									 SELECT @DiscountAmt = (@TotalAmt * DiscountPercentage) / 100,
											@IsPreApplied = IsPreApplied
									 FROM ClientInvoiceConfigMaster WITH (NOLOCK)
									 WHERE ClientID = @ClientID;

									 UPDATE InvoiceMaster
									   SET
										   TotalNetAmount = @TotalAmt,
										   BalanceDue = ISNULL(CASE
																   WHEN @IsPreApplied = 1
																   THEN @TotalAmt
																   ELSE @TotalAmt - @DiscountAmt
															   END, 0),
										   DiscountAmt = CASE
															 WHEN @IsPreApplied = 1
															 THEN 0
															 ELSE @DiscountAmt
														 END
									 WHERE InvoiceMasterID = @InvID;
									 SELECT @InvID;
								END
							ELSE
								BEGIN								
									
									DELETE FROM DBO.InvoiceMaster
											 WHERE [InvoiceMasterID] = @InvID;

									SELECT 0;
								END							 
						END;			 
			 
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH		  
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

