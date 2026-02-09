CREATE PROCEDURE [Usp_Service_Get_EmailToVendor]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 19-Jan-16
	-- Description	: EmailToVendor for individual EmailToVendorID
	--Parameters	: Exec [Usp_Service_Get_EmailToVendor] @EmailToVendorID=1
	-- =============================================
	@EmailToVendorID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT EV.EmailToVendorID
			,EV.FromEmailID
			,EmailTo=CASE WHEN EVT.VendorID IS NULL THEN EmailTo ELSE vm.Email END
			,EmailSubject
			,EmailBody
			,RequirementID
			,EV.UserID
			,EmailStatusID
			,IsMailSendToSubcontractor
			,BCC.BCCTo
			,CC.CCTo
			,EmailFrom=FEM.Email
			,FEM.Email
			,FEM.UserName
			,FEM.Password
			,CSM.ServerName
			,CSM.Port
			,CSM.IsSSLRequired
			,DisplayName=case when fem.ClientAccountTypeID=2 then 'Talon' else 
				'Rangam Consultants Inc.' end 
			
			,EVT.VendorID
		FROM EmailToVendor EV WITH (NOLOCK)
			LEFT JOIN EmailToVendorBCC BCC WITH(NOLOCK)
				ON BCC.EmailToVendorID=EV.EmailToVendorID
			LEFT JOIN EmailToVendorCC CC WITH(NOLOCK)
				ON CC.EmailToVendorID=EV.EmailToVendorID			
			LEFT JOIN FromEmailMaster FEM WITH(NOLOCK)
				ON FEM.FromEmailID=EV.FromEmailID
			LEFT JOIN CompanyServerMaster CSM WITH(NOLOCK) 
				ON CSM.CompanyServerID = FEM.CompanyServerID 
			LEFT JOIN EmailToVendorTxn evt WITH(NOLOCK)
				ON evt.EmailToVendorID=EV.EmailToVendorID
			LEFT JOIN VendorMaster VM WITH(NOLOCK)
				ON VM.VendorID=EVT.VendorID
		WHERE EV.EmailToVendorID = @EmailToVendorID

		SELECT EmailToVendorAttachmentID
			,EmailToVendorID
			,AttachmentName
			,AttachedDocument
			,DocumentExtension
			,DocumentType
			,CreatedModifiedDate
		FROM EmailToVendorAttachment WITH (NOLOCK)
		WHERE EmailToVendorID = @EmailToVendorID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

