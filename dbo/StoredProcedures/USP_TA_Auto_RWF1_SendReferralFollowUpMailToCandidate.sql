CREATE PROCEDURE [USP_TA_Auto_RWF1_SendReferralFollowUpMailToCandidate]
--===========================================================    
--Author  : Abhishek Dhoriya    
--Updated On : 02/01/2025   
--Description : Rangam Works Referral Flow Mail Content Per Candidate Notification Followup Mails    
--Parameters : Exec [USP_TA_Auto_RWF1_SendReferralFollowUpMailToCandidate] 1
--===========================================================    
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                   Description  
1.         02-01-2025               Abhishek                    Created the Procedure For Rangam Power Automate Workflow 1  
----------------------------------------------------------------------------------------------------  
*/
@ActualORTrialRun INT = 1
AS
	BEGIN
		BEGIN TRY
			DECLARE @TenantID INT
			, @EmailSentTypeIDCandidateReminder1 INT
			, @EmailSentTypeIDCandidateReminder2 INT
			, @EmailSentTypeIDCandidateReminder3 INT

			DECLARE @DurationFromCandidateRegistraionInDays1 INT
			DECLARE @DurationFromCandidateRegistraionInDays2 INT
			DECLARE @DurationFromCandidateRegistraionInDays3 INT
			DECLARE @EmailTitleCandidateReminder1 NVARCHAR(MAX) 
			DECLARE @EmailTitleCandidateReminder2 NVARCHAR(MAX) 
			DECLARE @EmailTitleCandidateReminder3 NVARCHAR(MAX)

			DECLARE @FromEmailID INT
			,@EmailTo  NVARCHAR(MAX)
			,@EmailSubject  NVARCHAR(MAX)
			,@EmailBody  NVARCHAR(MAX)
			,@EmailSentTypeID INT
			,@CandidateID INT
			,@RequirementID INT
			,@CompanyID INT
			,@UserTypeID TINYINT
			,@IsSecureEmail BIT

			SET @EmailSentTypeIDCandidateReminder1 = 28
			SET @EmailTitleCandidateReminder1 ='Candidate Referral - Reminder 1'
			SET @DurationFromCandidateRegistraionInDays1 = 2

			SET @EmailSentTypeIDCandidateReminder2 = 29
			SET @EmailTitleCandidateReminder2 ='Candidate Referral - Reminder 2' 
			SET @DurationFromCandidateRegistraionInDays2 = 5

			SET @EmailSentTypeIDCandidateReminder3 = 30
			SET @EmailTitleCandidateReminder3 ='Candidate Referral - Reminder 3'
			SET @DurationFromCandidateRegistraionInDays3 = 10
			CREATE Table #FinalDataTable(
				FromEmailID INT
				,EmailTo  NVARCHAR(MAX)
				,EmailSubject  NVARCHAR(MAX)
				,EmailBody  NVARCHAR(MAX)
				,EmailSentTypeID INT
				,CandidateID INT
				,RequirementID INT
				,CompanyID INT
				,UserTypeID TINYINT
				,IsSecureEmail BIT
				,DurationFromCandidateRegistraionInDays INT
			)
			INSERT INTO	#FinalDataTable(
				FromEmailID
				,EmailTo
				,EmailSubject
				,EmailBody
				,EmailSentTypeID
				,CandidateID 
				,RequirementID
				,CompanyID
				,UserTypeID
				,IsSecureEmail
				,DurationFromCandidateRegistraionInDays
				)
			SELECT
				1 AS EmailFromID
				,LOWER(CMST.Email) AS Email
				,TXN.Subject AS Subject
				,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(REPLACE(TXN.Body, '#LinkResetPassword#', dbo.udf_SC_GetClientPortalResetPswdUrl(CMST.Email)), '#CandidateFirstName#', CMST.FirstName)) AS EmailBody
				,@EmailSentTypeIDCandidateReminder1
				,CMST.CandidateID
				,NULL AS RequirementID
				,1 AS CompanyID
				,1 AS UserTypeID
				,0 AS IsSecureEmail
				,DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) As DurationFromCandidateRegistraionInDays
			FROM CandidateMaster CMST WITH (NOLOCK)
				INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
				INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
				INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
				INNER JOIN EmailForgotPasswordToken EFPWT  WITH (NOLOCK) ON LOWER(CMST.Email) = LOWER(EFPWT.Email)
			WHERE 
				TXN.Title = @EmailTitleCandidateReminder1 
				AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) > @DurationFromCandidateRegistraionInDays1)
				AND CMST.CandidateID IN
				(
					SELECT DISTINCT CM.CandidateID --, ETC.EmailSentTypeID
					FROM CandidateMaster CM 
					INNER JOIN CandidateReferral CRR ON CRR.CandidateID = CM.CandidateID
					LEFT JOIN (
						SELECT CandidateID, MAX(LoginTimeStamp) AS LastLogin
						FROM CandidateLoginTxn
						GROUP BY CandidateID
					) CLTT ON CLTT.CandidateID = CM.CandidateID
					LEFT JOIN (
						SELECT CR.CandidateID, MAX(ETCC.EmailToCandidateID) AS EmailToCandidateID
						FROM CandidateReferral CR
							JOIN EmailToCandidateTxn ETCTXN ON CR.CandidateID = ETCTXN.CandidateID
							JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
						WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDCandidateReminder1, @EmailSentTypeIDCandidateReminder2, @EmailSentTypeIDCandidateReminder3)
						GROUP BY CR.CandidateID
					) ETC ON ETC.CandidateID = CM.CandidateID
					WHERE CLTT.LastLogin IS NULL
					AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30)) 
					AND ETC.EmailToCandidateID IS NULL
				)
		
			INSERT INTO	#FinalDataTable
				(
				FromEmailID
				,EmailTo
				,EmailSubject
				,EmailBody
				,EmailSentTypeID
				,CandidateID
				,RequirementID
				,CompanyID
				,UserTypeID
				,IsSecureEmail
				,DurationFromCandidateRegistraionInDays
				)
			SELECT
				1 AS EmailFromID
				,LOWER(CMST.Email) AS Email
				,TXN.Subject AS Subject
				,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(REPLACE(TXN.Body, '#LinkResetPassword#', dbo.udf_SC_GetClientPortalResetPswdUrl(CMST.Email)), '#CandidateFirstName#', CMST.FirstName)) AS EmailBody
				,@EmailSentTypeIDCandidateReminder2
				,CandidateID
				,NULL AS RequirementID
				,1 AS CompanyID
				,1 AS UserTypeID
				,0 AS IsSecureEmail
				,DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) As DurationFromCandidateRegistraionInDays	
			FROM CandidateMaster CMST WITH (NOLOCK)
				INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
				INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
				INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
				INNER JOIN EmailForgotPasswordToken EFPWT  WITH (NOLOCK) ON LOWER(CMST.Email) = LOWER(EFPWT.Email)
			WHERE 
				TXN.Title = @EmailTitleCandidateReminder2
				AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) > @DurationFromCandidateRegistraionInDays2)
				AND CMST.CandidateID IN
				(
					SELECT 
						CM.CandidateID  --, ETC.EmailSentTypeID
					FROM CandidateMaster CM 
					INNER JOIN CandidateReferral CRR ON CRR.CandidateID = CM.CandidateID
					LEFT JOIN (
						SELECT 
							DISTINCT CandidateID
							,MAX(LoginTimeStamp) AS LastLogin
						FROM CandidateLoginTxn
						GROUP BY CandidateID
					) CLTT ON CLTT.CandidateID = CM.CandidateID
					LEFT JOIN (
						SELECT 
							CR.CandidateID
							,MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
						FROM CandidateReferral CR
							JOIN EmailToCandidateTxn ETCTXN ON CR.CandidateID = ETCTXN.CandidateID
							JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
						WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDCandidateReminder1, @EmailSentTypeIDCandidateReminder2,@EmailSentTypeIDCandidateReminder3)
						GROUP BY CR.CandidateID
					) ETC ON ETC.CandidateID = CM.CandidateID
					WHERE CLTT.LastLogin IS NULL
						AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30))
						AND ETC.EmailSentTypeID IS NOT NULL
						AND  ETC.EmailSentTypeID IN (@EmailSentTypeIDCandidateReminder1)
				)

			INSERT INTO	#FinalDataTable
				(
				FromEmailID
				,EmailTo
				,EmailSubject
				,EmailBody
				,EmailSentTypeID
				,CandidateID
				,RequirementID
				,CompanyID
				,UserTypeID
				,IsSecureEmail
				,DurationFromCandidateRegistraionInDays
				)
			SELECT
				1 AS EmailFromID
				,LOWER(CMST.Email) AS Email
				,TXN.Subject AS Subject
				,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(REPLACE(TXN.Body, '#LinkResetPassword#', dbo.udf_SC_GetClientPortalResetPswdUrl(CMST.Email)), '#CandidateFirstName#', CMST.FirstName)) AS EmailBody
				,@EmailSentTypeIDCandidateReminder3
				,CandidateID
				,NULL AS RequirementID
				,1 AS CompanyID
				,1 AS UserTypeID
				,0 AS IsSecureEmail
				,DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) As DurationFromCandidateRegistraionInDays
					
			FROM CandidateMaster CMST WITH (NOLOCK)
				INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
				INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
				INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
				INNER JOIN EmailForgotPasswordToken EFPWT  WITH (NOLOCK) ON LOWER(CMST.Email) = LOWER(EFPWT.Email)
			WHERE 
				TXN.Title = @EmailTitleCandidateReminder3
				AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) > @DurationFromCandidateRegistraionInDays3)
				AND CMST.CandidateID IN
				(
					SELECT 
						CM.CandidateID  --, ETC.EmailSentTypeID
					FROM CandidateMaster CM 
					INNER JOIN CandidateReferral CRR ON CRR.CandidateID = CM.CandidateID
					LEFT JOIN (
						SELECT 
							DISTINCT CandidateID
							,MAX(LoginTimeStamp) AS LastLogin
						FROM CandidateLoginTxn
						GROUP BY CandidateID
					) CLTT ON CLTT.CandidateID = CM.CandidateID
					LEFT JOIN (
						SELECT 
							CR.CandidateID
							,MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
						FROM CandidateReferral CR
							JOIN EmailToCandidateTxn ETCTXN ON CR.CandidateID = ETCTXN.CandidateID
							JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
						WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDCandidateReminder1, @EmailSentTypeIDCandidateReminder2,@EmailSentTypeIDCandidateReminder3)
						GROUP BY CR.CandidateID
					) ETC ON ETC.CandidateID = CM.CandidateID
					WHERE CLTT.LastLogin IS NULL
						AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30))
						AND ETC.EmailSentTypeID IS NOT NULL
						AND  ETC.EmailSentTypeID IN (@EmailSentTypeIDCandidateReminder2)
				)
		
		IF (@ActualORTrialRun = 0)
			BEGIN
				DECLARE TempCursor CURSOR FOR
				SELECT -- Top 1
						FromEmailID
						,EmailTo
						,EmailSubject
						,EmailBody
						,EmailSentTypeID
						,CandidateID
						,RequirementID
						,CompanyID
						,UserTypeID
						,IsSecureEmail
					FROM #FinalDataTable;

				-- Open the cursor
				OPEN TempCursor;

				-- Fetch the first row
				FETCH NEXT FROM TempCursor INTO @FromEmailID ,@EmailTo,@EmailSubject,@EmailBody,@EmailSentTypeID,@CandidateID,@RequirementID,@CompanyID,@UserTypeID,@IsSecureEmail;

				-- Loop through the rows
				WHILE @@FETCH_STATUS = 0
				BEGIN
				IF (@EmailBody IS NOT NULL AND @EmailTo IS NOT NULL)
					BEGIN
						-- Execute the stored procedure for each row
						EXEC Usp_SC_IU_EmailToCandidate @FromEmailID ,@EmailTo,@EmailSubject,@EmailBody,@EmailSentTypeID,@CandidateID,@RequirementID,NULL , NULL,  NULL, NULL,NULL,0,@CompanyID,@UserTypeID,@IsSecureEmail,NULL,NULL,NULL;
					END
				-- Fetch the next row
				FETCH NEXT FROM TempCursor INTO @FromEmailID ,@EmailTo,@EmailSubject,@EmailBody,@EmailSentTypeID,@CandidateID,@RequirementID,@CompanyID,@UserTypeID,@IsSecureEmail;
				END;
				-- Close and deallocate the cursor
				CLOSE TempCursor;
				DEALLOCATE TempCursor;
				-- Drop the temporary table
				
				END

			ELSE IF (@ActualORTrialRun =1)
				BEGIN
					SELECT * FROM #FinalDataTable
				END
			DROP TABLE #FinalDataTable;
		END TRY
		BEGIN CATCH
			EXEC dbo.uspErrorHandling;
		END CATCH;
	END

GO

