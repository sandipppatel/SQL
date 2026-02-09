
CREATE PROCEDURE [usp_IU_ClientAmendment]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 09-Nov-2017
-- Description	: Insert Client Amendment Details to ClientAmendment table 
-- Parameters	: Exec [usp_IU_ClientAmendment]
			 
-- =============================================
-- Add the parameters for the stored procedure here
    @ClientAmendmentID INT = 0 ,
    @ClientID int = 0,
    @AmendmentName varchar(500) = NULL,
    @Details varchar(2000) = NULL,
    @EffectiveDate datetime = NULL,
    @RequestedBy varchar(100) = '',
    @RequestedReceiveDate datetime = NULL,
    @CreatedOrModifiedBy int = 0 ,

	---- CLIENT AMENDMENT DOCUMENTS UPLOAD PARAMETERS
	@IsFileUpdate BIT=0,
	@ClientAmendmentDocumentID int = 0 ,
	@DocumentName varchar(300)  = NULL,
	@DocumentContent varbinary(max) = NULL,
	@DocumentExtension varchar(10) = NULL,
	@DocumentType varchar(255) = NULL
 
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;

	BEGIN TRANSACTION;
	 
	   --IF (@ClientID <> 0 AND @ClientID IS NOT NULL) AND (@AmendmentName IS NOT NULL AND @AmendmentName <> '') 
		  --BEGIN
			 DECLARE @ID INT
			 IF @ClientAmendmentID = 0 
				BEGIN
				    INSERT INTO [dbo].[ClientAmendment]
							([ClientID]
							,[AmendmentName]
							,[Details]
							,[EffectiveDate]
							,[RequestedBy]
							,[RequestedReceiveDate]
							,[CreatedBy]
							,[CreatedDate]
							)
					    VALUES
							(@ClientID 
							,@AmendmentName 
							,@Details 
							,@EffectiveDate 
							,@RequestedBy 
							,@RequestedReceiveDate 
							,@CreatedOrModifiedBy 
							,GETDATE() 
							)
			 		 SET @ID = IDENT_CURRENT('ClientAmendment')
				END
			 ELSE
				BEGIN

						  UPDATE [dbo].[ClientAmendment]
							SET [AmendmentName] = @AmendmentName
							   ,[Details] = @Details
							   ,[EffectiveDate] = @EffectiveDate
							   ,[RequestedBy] = @RequestedBy
							   ,[RequestedReceiveDate] = @RequestedReceiveDate
							   ,[ModifiedBy] = @CreatedOrModifiedBy
							   ,[ModifiedDate] = GETDATE()
						   WHERE  ClientAmendmentID = @ClientAmendmentID AND [ClientID] = @ClientID
						   SET @ID = IDENT_CURRENT('ClientAmendment')
				END

			 IF @ID > 0 AND @IsFileUpdate=1 
				BEGIN
				    EXEC [dbo].[usp_IU_ClientAmendmentDocument] 
						  @ClientAmendmentDocumentID = 0,
						   @ClientAmendmentID = @ID ,
						   @DocumentName = @DocumentName,
						   @DocumentContent = @DocumentContent,
						   @DocumentExtension = @DocumentExtension ,
						   @DocumentType = @DocumentType ,
						   @CreatedBy = @CreatedOrModifiedBy
						   -- @CreatedDate = ''
				END
		  --END

	COMMIT TRANSACTION; 
	  SET NOCOUNT OFF;
	SELECT @ClientAmendmentID AS ClientAmendmentID

	END TRY       
		  BEGIN CATCH
			 IF @@TRANCOUNT > 0 
				BEGIN
				    ROLLBACK TRANSACTION;
				END 
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

