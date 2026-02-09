
CREATE PROCEDURE [usp_IU_ClientAmendmentDocument]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 09-Nov-2017
-- Description	: Insert Client Amendment Document to ClientAmendmentDocument table 
-- Parameters	: Exec [usp_IU_ClientAmendmentDocument]
-- =============================================
-- Add the parameters for the stored procedure here		
	@ClientAmendmentDocumentID int = 0 ,
     @ClientAmendmentID int = 0,
	@DocumentName varchar(300)  = NULL,
	@DocumentContent varbinary(max) = NULL,
	@DocumentExtension varchar(10) = NULL,
	@DocumentType varchar(255) = NULL,
	@CreatedBy int = 0-- ,
	--@CreatedDate datetime = NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	BEGIN TRANSACTION;
	 
	   IF @ClientAmendmentID <> 0 
		  BEGIN
			 INSERT INTO [dbo].[ClientAmendmentDocument]
					  ([ClientAmendmentID]
					  ,[DocumentName]
					  ,[DocumentContent]
					  ,[DocumentExtension]
					  ,[DocumentType]
					  ,[CreatedBy]
					  ,[CreatedDate])
				 VALUES
					  (@ClientAmendmentID
					  ,@DocumentName
					  ,@DocumentContent
					  ,@DocumentExtension
					  ,@DocumentType
					  ,@CreatedBy
					  ,GetDate())

			 SET @ClientAmendmentDocumentID = IDENT_CURRENT('ClientAmendmentDocument')
		  END

	COMMIT TRANSACTION;   
	SELECT @ClientAmendmentDocumentID AS ClientAmendmentDocumentID
	END TRY       
		  BEGIN CATCH
			 IF @@TRANCOUNT > 0 
				BEGIN
				    ROLLBACK TRANSACTION;
				END 
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

/****** Object:  StoredProcedure [dbo].[usp_IU_ClientAmendment]    Script Date: 11/9/2017 1:44:23 AM ******/
SET ANSI_NULLS ON

GO

