
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06-12-2015
-- Description: Get Usp_Get_VendorMaster
-- Parameters	:	Exec [Usp_Get_EmailToCandidateAttachment]  1
-- =============================================
CREATE PROCEDURE [dbo].[Usp_Get_EmailToCandidateAttachment]
	@EmailToCandidateAttachmentID INT =0	
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	SELECT	EmailToCandidateAttachmentID
			,[EmailToCandidateID]
			,[AttachmentName]
			,[AttachedDocument]
			,[DocumentExtension]
			,[DocumentType]
			,[CreatedModifiedDate]
			FROM [EmailToCandidateAttachment] WITH(NOLOCK)
      		WHERE EmailToCandidateAttachmentID=@EmailToCandidateAttachmentID
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

