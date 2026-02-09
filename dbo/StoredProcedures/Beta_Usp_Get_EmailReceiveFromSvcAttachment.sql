CREATE PROCEDURE [Beta_Usp_Get_EmailReceiveFromSvcAttachment]
-- =============================================
-- Author:		Sweta Rana
-- Create date: 21-11-2018
-- Description: Get [Beta_Usp_Get_EmailReceiveFromSvcAttachment]
-- Parameters	:	Exec [Beta_Usp_Get_EmailReceiveFromSvcAttachment]  1075274,1
-- =============================================
	@EmailReceiveFromSvcAttachmentID INT=null
	,@CompanyID TINYINT = 1
	,@EmailReceiveFromSvcID INT=0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	IF EXISTS(SELECT 1 From EmailReceiveFromSvcMaster WITH(NOLOCK) where EmailReceiveFromSvcID=@EmailReceiveFromSvcID AND CompanyID = @CompanyID)
	BEGIN
		SELECT EmailReceiveFromSvcAttachmentID
			,EmailReceiveFromSvcID
			,AttachmentName
			,AttachedDocument
			,DocumentExtension
			,DocumentType
			,CreatedModifiedDate 
				FROM EmailReceiveFromSvcAttachment WITH(NOLOCK)
			 WHERE EmailReceiveFromSvcAttachmentID=@EmailReceiveFromSvcAttachmentID
			 AND CompanyID = @CompanyID
			 AND EmailReceiveFromSvcID=@EmailReceiveFromSvcID
	END
	ELSE
	BEGIN
		SELECT EmailReceiveFromSvcAttachmentID
			,EmailReceiveFromSvcID
			,AttachmentName
			,AttachedDocument
			,DocumentExtension
			,DocumentType
			,CreatedModifiedDate 
				FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment WITH(NOLOCK)
			 WHERE EmailReceiveFromSvcAttachmentID=@EmailReceiveFromSvcAttachmentID
			 AND EmailReceiveFromSvcID=@EmailReceiveFromSvcID
	END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

