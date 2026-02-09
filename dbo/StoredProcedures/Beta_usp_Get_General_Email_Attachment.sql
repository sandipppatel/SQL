CREATE PROCEDURE [Beta_usp_Get_General_Email_Attachment]
-- =============================================
-- Author:		Sweta Rana
-- Create date: 8 Aug 2023
-- get the defaulr document for email attachment
-- =============================================

	@CompanyID tinyint=0,
	@ClientID INT=0,
	@Description Varchar(200)=NULL
    
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	select c.GeneralAttachmentDocumentID as EmailToCandidateAttachmentID
		,c.FileName as AttachmentName
		,c.FileExtension as DocumentExtension
		,c.FileType as DocumentType	
		,c.FileDocument as AttachedDocument
	FROM GeneralAttachmentDocument c WITH (NOLOCK)
	WHERE (c.Description IS NOT NULL AND  c.Description=@Description) AND c.CompanyID=@CompanyID
	--AND (c.ClientID > 0 AND c.ClientID=@ClientID)
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

