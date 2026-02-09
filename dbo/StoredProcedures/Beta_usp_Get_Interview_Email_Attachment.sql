

CREATE PROCEDURE [dbo].[Beta_usp_Get_Interview_Email_Attachment]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 20/05/2021
-- get the defaulr document on interview template
-- =============================================

	@CompanyID tinyint=0,
	@ClientID INT=0 
    
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	select c.ClientGeneralDocumentID as EmailToCandidateAttachmentID
		,c.FileName as AttachmentName
		,c.FileExtension as DocumentExtension
		,c.FileType as DocumentType	
	FROM ClientGeneralDocument c WITH (NOLOCK)
	WHERE c.DocumentType=4 --interview doccument 
		AND  ClientID=@ClientID AND c.CompanyID=@CompanyID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

