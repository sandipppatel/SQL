CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_Get_PreparedEmailTemplatesForTicket]
-- =============================================
-- Author:		Hrishikesh Nangare
-- Create date: 25-06-2025
-- Description:	Get Prepared Email Templates For Ticket
-- ======================================================================
@EmailTemplates TT_SC_EmailTemplateType READONLY
AS
BEGIN
	SET NOCOUNT ON;
		BEGIN TRY
			
			DECLARE @TempEmailTemplates TABLE (
				RowNum INT IDENTITY(1,1),
				EmailTo NVARCHAR(MAX),
				EmailSubject NVARCHAR(MAX),
				EmailBody NVARCHAR(MAX),
				CCTo NVARCHAR(MAX),
				BCCTo NVARCHAR(MAX),
				TenantTemplateTxnID INT
			);

			INSERT INTO @TempEmailTemplates (
				EmailTo, 
				EmailSubject, 
				EmailBody, 
				CCTo, 
				BCCTo, 
				TenantTemplateTxnID
			)
			SELECT 
				EmailTo, 
				EmailSubject, 
				EmailBody, 
				CCTo, 
				BCCTo, 
				TenantTemplateTxnID
			FROM @EmailTemplates;
						
			DECLARE @CurrentRow INT = 1, @MaxRowNum INT;
			SELECT @MaxRowNum = COUNT(1) FROM @TempEmailTemplates;

			DECLARE 
				@EmailTo NVARCHAR(MAX),
				@EmailSubject NVARCHAR(MAX),
				@EmailBody NVARCHAR(MAX),
				@CCTo NVARCHAR(MAX),
				@BCCTo NVARCHAR(MAX),
				@TenantTemplateTxnID INT,
				@InsertedID INT;

			DECLARE @InsertedIDs TABLE (EmailToCandidateID INT);

			WHILE @CurrentRow <= @MaxRowNum
			BEGIN
				SELECT 
					@EmailTo = EmailTo,
					@EmailSubject = EmailSubject,
					@EmailBody = EmailBody,
					@CCTo = CCTo,
					@BCCTo = BCCTo,
					@TenantTemplateTxnID = TenantTemplateTxnID
				FROM @TempEmailTemplates
				WHERE RowNum = @CurrentRow;

				INSERT INTO @InsertedIDs (EmailToCandidateID)
				EXEC @InsertedID = dbo.Usp_SC_CaseManagement_IU_Notification
					@EmailTo = @EmailTo,
					@EmailSubject = @EmailSubject,
					@EmailBody = @EmailBody,
					@CCTo = @CCTo,
					@BCCTo = @BCCTo,
					@TenantTemplateTxnID = @TenantTemplateTxnID;

				SET @CurrentRow += 1;
			END
			
			SELECT 
				EC.EmailToCandidateID,
				ECT.TenantTemplateTxnID,
				TTT.ForInternalUser,
				CSM.ServerName,
				CSM.Port,
				CSM.IsSSLRequired,
				CSM.IsSMTPOrPOP3,
				FM.Email,
				FM.UserName,
				FM.Password,
				EmailTo = EC.EmailTo,
				CCTo = CC.CCTo,
				BCCTo = BCC.BCCTo,
				EC.EmailSubject,
				EC.EmailBody,
				IsModernAuth = CAST(1 AS BIT)
			FROM EmailToCandidate EC WITH(NOLOCK)
			INNER JOIN EmailToCandidateTenantTemplateTxn ECT ON ECT.EmailToCandidateID = EC.EmailToCandidateID
			INNER JOIN TenantTemplateTxn TTT ON TTT.TenantTemplateTxnID = ECT.TenantTemplateTxnID
			INNER JOIN FromEmailMaster FM WITH(NOLOCK) ON FM.FromEmailID = EC.FromEmailID
			INNER JOIN CompanyServerMaster CSM WITH(NOLOCK) ON CSM.CompanyServerID = FM.CompanyServerID
			LEFT JOIN EmailToCandidateCC CC WITH(NOLOCK) ON CC.EmailToCandidateID = EC.EmailToCandidateID
			LEFT JOIN EmailToCandidateBCC BCC WITH(NOLOCK) ON BCC.EmailToCandidateID = EC.EmailToCandidateID
			WHERE EC.EmailToCandidateID IN (SELECT EmailToCandidateID FROM @InsertedIDs);
		END TRY
		BEGIN CATCH
			EXEC uspErrorHandling;
		END CATCH

	SET NOCOUNT OFF;
END

GO

