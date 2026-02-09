CREATE PROCEDURE [Beta_Usp_Get_EmailToVendor]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 22-1-2019
	-- Description	: EmailToVendor for individual EmailToVendorID
	--Parameters	: Exec [Usp_Get_EmailToVendor] @EmailToVendorID=1
	-- =============================================
	@EmailToVendorID INT = 0,
	@CompanyID TinyINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT EV.EmailToVendorID
			,EV.FromEmailID
			,EmailTo
			,EmailSubject
			,EmailBody
			,EmailSentDate
			,RequirementID
			,EV.UserID
			,EmailStatusID
			,IsMailSendToSubcontractor
			,BCC.BCCTo
			,CC.CCTo
			,EmailFrom=FEM.Email
		FROM EmailToVendor EV WITH (NOLOCK)
			LEFT JOIN EmailToVendorBCC BCC WITH(NOLOCK)
				ON BCC.EmailToVendorID=EV.EmailToVendorID
			LEFT JOIN EmailToVendorCC CC WITH(NOLOCK)
				ON CC.EmailToVendorID=EV.EmailToVendorID			
			LEFT JOIN FromEmailMaster FEM WITH(NOLOCK)
				ON FEM.FromEmailID=EV.FromEmailID
		WHERE EV.EmailToVendorID = @EmailToVendorID
		AND EV.CompanyID=@CompanyID

		SELECT EmailToVendorAttachmentID
			,EmailToVendorID
			,AttachmentName
			,AttachedDocument
			,DocumentExtension
			,DocumentType
			,CreatedModifiedDate
		FROM EmailToVendorAttachment WITH (NOLOCK)
		WHERE EmailToVendorID = @EmailToVendorID
		AND  CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

