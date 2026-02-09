

CREATE PROCEDURE [USP_TA_Auto_RWF4_SendJobSearchFollowUpMailToCandidate]
--===========================================================    
--Author  : Abhishek Dhoriya    
--Updated On : 02/23/2025   
--Description : Rangam Works Referral Flow Mail Content Per Candidate Notification Followup Mails    
--Parameters : Exec [USP_TA_Auto_RWF4_SendJobSearchFollowUpMailToCandidate] 1
--===========================================================    
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                   Description  
1.         02-23-2025               Abhishek                    Created the Procedure For Rangam Power Automate Workflow 4 -Job Search 
----------------------------------------------------------------------------------------------------  
*/ 
@ActualORTrialRun INT = 1
AS
BEGIN
	BEGIN TRY
		DECLARE @TenantID INT
		DECLARE @EmailSentTypeIDJobSearchInitial INT
		DECLARE @EmailSentTypeIDJobSearchReminder1 INT
		DECLARE @EmailSentTypeIDJobSearchReminder2 INT
		DECLARE @DurationFromCandidateRegistraionInDays INT
		DECLARE @DurationFromCandidateRegistraionInDays1 INT
		DECLARE @DurationFromCandidateRegistraionInDays2 INT
		DECLARE @DurationFromCandidateRegistraionInDays3 INT
		DECLARE @JobSearchInitialTitle NVARCHAR(MAX) 
		DECLARE @JobSearchReminderTitle1 NVARCHAR(MAX) 
		DECLARE @JobSearchReminderTitle2 NVARCHAR(MAX)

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

		SET @TenantID = 31
		SET @EmailSentTypeIDJobSearchInitial = 35
		SET @EmailSentTypeIDJobSearchReminder1 = 36
		SET @EmailSentTypeIDJobSearchReminder2 = 37
		SET @DurationFromCandidateRegistraionInDays = 4   -- (4 Days From First Login)
		SET @DurationFromCandidateRegistraionInDays1 = 11 -- (11 Days From First Login)
		SET @DurationFromCandidateRegistraionInDays2 = 16 -- (16 Days From First Login)
		SET @DurationFromCandidateRegistraionInDays3 = 31    -- (31 Days From First Login Recurring)
		SET @JobSearchInitialTitle = 'Job Search - Initial'
		SET @JobSearchReminderTitle1 = 'Job Search - Reminder 1'
		SET @JobSearchReminderTitle2 = 'Job Search - Reminder 2'
		
		CREATE TABLE #FinalDataTable
		(
			FromEmailID INT
			,EmailTo  NVARCHAR(MAX)
			,EmailSubject  NVARCHAR(MAX)
			,EmailBody  NVARCHAR(MAX)
			,EmailSentTypeID INT
			,CandidateID INT
			,RequirementID INT
			,UserID INT
			,CompanyID INT
			,UserTypeID TINYINT
			,IsSecureEmail BIT
			,LinkID  NVARCHAR(MAX)
			,DurationFromCandidateRegistraionInDays INT
		);
		INSERT INTO #FinalDataTable
		( 
			FromEmailID
			,EmailTo
			,EmailSubject
			,EmailBody
			,EmailSentTypeID
			,CandidateID
			,RequirementID
			,UserID
			,CompanyID
			,UserTypeID
			,IsSecureEmail
			,DurationFromCandidateRegistraionInDays
		)
		SELECT
			1 AS EmailFromID
			,LOWER(CMST.Email) AS Email
			,TXN.Subject AS Subject
			,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(TXN.Body, '#CandidateFirstName#', CMST.FirstName)) AS EmailBody
			,@EmailSentTypeIDJobSearchInitial  AS EmailSentTypeID
			,CMST.CandidateID
			,NULL AS RequirementID
			,1  AS UserID
			,1 AS CompanyID
			,1 AS UserTypeID
			,0 AS IsSecureEmail
			,DATEDIFF(DAY,CMST.CreatedDate, GETDATE())
		FROM CandidateMaster CMST WITH (NOLOCK)
			INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
			INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
			INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
		WHERE 
			TXN.Title = @JobSearchInitialTitle 
			AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) > @DurationFromCandidateRegistraionInDays)
			AND CMST.CandidateID IN(
				SELECT 
					DISTINCT
					CM.CandidateID AS CandidateID
					--,DATEDIFF(HOUR, CM.CreatedDate, GETDATE()) AS DurationFromRegistration
				--	,ETC.EmailSentTypeID
				FROM CandidateMaster CM 
					INNER JOIN CandidateLoginTxn CLTXN ON CM.CandidateID = CLTXN.CandidateID
					LEFT JOIN (
								SELECT 
									ETCTXN.CandidateID, 
									MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
								FROM EmailToCandidateTxn ETCTXN 
									JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
								WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDJobSearchInitial, @EmailSentTypeIDJobSearchReminder1, @EmailSentTypeIDJobSearchReminder2)
								--WHERE ETCC.EmailSentTypeID IN (35,36,37)
								GROUP BY ETCTXN.CandidateID
							) SUBQRY ON SUBQRY.CandidateID = CM.CandidateID
				WHERE CM.CandidateID NOT IN (SELECT  CandidateID FROM CandidateSearchHistory)
				AND SUBQRY.EmailSentTypeID IS NULL
				AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30))
			--ORDER By 1
			)
		
		INSERT INTO #FinalDataTable
		( 
			FromEmailID
			,EmailTo
			,EmailSubject
			,EmailBody
			,EmailSentTypeID
			,CandidateID
			,RequirementID
			,UserID
			,CompanyID
			,UserTypeID
			,IsSecureEmail
			,DurationFromCandidateRegistraionInDays
		)
		SELECT
			1 AS EmailFromID
			,LOWER(CMST.Email) AS Email
			,TXN.Subject AS Subject
			,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(TXN.Body, '#CandidateFirstName#', CMST.FirstName)) AS EmailBody
			,@EmailSentTypeIDJobSearchReminder1
			,CMST.CandidateID
			,NULL AS RequirementID
			,1  AS UserID
			,1 AS CompanyID
			,1 AS UserTypeID
			,0 AS IsSecureEmail
			,DATEDIFF(DAY,CMST.CreatedDate, GETDATE())
		FROM CandidateMaster CMST WITH (NOLOCK)
			INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
			INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
			INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
		WHERE 
			TXN.Title = @JobSearchReminderTitle1
			AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE())> @DurationFromCandidateRegistraionInDays1)
			AND CMST.CandidateID IN(
			SELECT 
				DISTINCT
				CM.CandidateID AS CandidateID
				--,DATEDIFF(HOUR, CM.CreatedDate, GETDATE()) AS DurationFromRegistration
			--	,ETC.EmailSentTypeID
			FROM CandidateMaster CM 
				INNER JOIN CandidateLoginTxn CLTXN ON CM.CandidateID = CLTXN.CandidateID
				LEFT JOIN (
							SELECT 
								ETCTXN.CandidateID, 
								MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
							FROM EmailToCandidateTxn ETCTXN 
								JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
							WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDJobSearchInitial, @EmailSentTypeIDJobSearchReminder1, @EmailSentTypeIDJobSearchReminder2)
							--WHERE ETCC.EmailSentTypeID IN (35,36,37)
							GROUP BY ETCTXN.CandidateID
						) ETC ON ETC.CandidateID = CM.CandidateID
			WHERE CM.CandidateID NOT IN (SELECT  CandidateID FROM CandidateSearchHistory)
				AND ETC.EmailSentTypeID IS NOT NULL
				AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30))
				AND  ETC.EmailSentTypeID IN (@EmailSentTypeIDJobSearchInitial)
			--ORDER By 1
			)

		INSERT INTO #FinalDataTable
		( 
			FromEmailID
			,EmailTo
			,EmailSubject
			,EmailBody
			,EmailSentTypeID
			,CandidateID
			,RequirementID
			,UserID
			,CompanyID
			,UserTypeID
			,IsSecureEmail
			,DurationFromCandidateRegistraionInDays
		)
		SELECT
			1 AS EmailFromID
			,LOWER(CMST.Email) AS Email
			,TXN.Subject AS Subject
			,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(TXN.Body, '#CandidateFirstName#', CMST.FirstName)) AS EmailBody
			,@EmailSentTypeIDJobSearchReminder2
			,CMST.CandidateID
			,NULL AS RequirementID
			,1  AS UserID
			,1 AS CompanyID
			,1 AS UserTypeID
			,0 AS IsSecureEmail
			,DATEDIFF(DAY,CMST.CreatedDate, GETDATE())
		FROM CandidateMaster CMST WITH (NOLOCK)
			INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
			INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
			INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
		WHERE 
			TXN.Title = @JobSearchReminderTitle2
			AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) > @DurationFromCandidateRegistraionInDays2)
			AND CMST.CandidateID IN(
			SELECT 
				DISTINCT
				CM.CandidateID AS CandidateID
				--,DATEDIFF(HOUR, CM.CreatedDate, GETDATE()) AS DurationFromRegistration
				--,ETC.EmailSentTypeID
			FROM CandidateMaster CM 
				INNER JOIN CandidateLoginTxn CLTXN ON CM.CandidateID = CLTXN.CandidateID
				LEFT JOIN (
							SELECT 
								ETCTXN.CandidateID, 
								MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
							FROM EmailToCandidateTxn ETCTXN 
								JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
							WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDJobSearchInitial, @EmailSentTypeIDJobSearchReminder1, @EmailSentTypeIDJobSearchReminder2)
							GROUP BY ETCTXN.CandidateID
						) ETC ON ETC.CandidateID = CM.CandidateID
			WHERE CM.CandidateID NOT IN (SELECT  CandidateID FROM CandidateSearchHistory)
				AND ETC.EmailSentTypeID IS NOT NULL
				AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30))
				AND  ETC.EmailSentTypeID IN (@EmailSentTypeIDJobSearchReminder1)
			)
			
		INSERT INTO #FinalDataTable
		( 
			FromEmailID
			,EmailTo
			,EmailSubject
			,EmailBody
			,EmailSentTypeID
			,CandidateID
			,RequirementID
			,UserID
			,CompanyID
			,UserTypeID
			,IsSecureEmail
			,DurationFromCandidateRegistraionInDays
		)
		SELECT
			1 AS EmailFromID
			,LOWER(CMST.Email) AS Email
			,TXN.Subject AS Subject
			,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(TXN.Body, '#CandidateFirstName#', CMST.FirstName)) AS EmailBody
			,@EmailSentTypeIDJobSearchReminder2
			,CMST.CandidateID
			,NULL AS RequirementID
			,1  AS UserID
			,1 AS CompanyID
			,1 AS UserTypeID
			,0 AS IsSecureEmail
			,DATEDIFF(DAY,CMST.CreatedDate, GETDATE())
			FROM CandidateMaster CMST WITH (NOLOCK)
				INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
				INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
				INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
			WHERE 
			TXN.Title = @JobSearchReminderTitle2
			AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) > @DurationFromCandidateRegistraionInDays3)
			AND CMST.CandidateID IN(
			SELECT 
				DISTINCT
				CM.CandidateID AS CandidateID
				--,DATEDIFF(HOUR, CM.CreatedDate, GETDATE()) AS DurationFromRegistration
				--,ETC.EmailSentTypeID
			FROM CandidateMaster CM 
				INNER JOIN CandidateLoginTxn CLTXN ON CM.CandidateID = CLTXN.CandidateID
				LEFT JOIN (
							SELECT 
								ETCTXN.CandidateID, 
								MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
							FROM EmailToCandidateTxn ETCTXN 
								JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
							WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDJobSearchInitial, @EmailSentTypeIDJobSearchReminder1, @EmailSentTypeIDJobSearchReminder2)
							GROUP BY ETCTXN.CandidateID
						) ETC ON ETC.CandidateID = CM.CandidateID
			WHERE CM.CandidateID NOT IN (SELECT  CandidateID FROM CandidateSearchHistory)
				AND ETC.EmailSentTypeID IS NOT NULL
				AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30))
				AND  ETC.EmailSentTypeID IN (@EmailSentTypeIDJobSearchReminder2)
			)

		IF (@ActualORTrialRun = 0)
			BEGIN
				DECLARE TempCursor CURSOR FOR
				SELECT Top 1 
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
				FROM #FinalDataTable
				OPEN TempCursor;
				-- Fetch the first row
				FETCH NEXT FROM TempCursor INTO @FromEmailID ,@EmailTo,@EmailSubject,@EmailBody,@EmailSentTypeID,@CandidateID,@RequirementID,@CompanyID,@UserTypeID,@IsSecureEmail;
				-- Loop through the rows
				WHILE @@FETCH_STATUS = 0
					BEGIN
					-- Execute the stored procedure for each row
						IF (@EmailBody IS NOT NULL AND @EmailTo IS NOT NULL)
							BEGIN
								EXEC Usp_SC_IU_EmailToCandidate @FromEmailID ,@EmailTo,@EmailSubject,@EmailBody,@EmailSentTypeID,@CandidateID,@RequirementID,NULL , NULL,  NULL, NULL,  0,@CompanyID,@UserTypeID,@IsSecureEmail;
							END
						-- Fetch the next row
						FETCH NEXT FROM TempCursor INTO @FromEmailID ,@EmailTo,@EmailSubject,@EmailBody,@EmailSentTypeID,@CandidateID,@RequirementID,@CompanyID,@UserTypeID,@IsSecureEmail;
					END;
				-- Close and deallocate the cursor
				CLOSE TempCursor;
				DEALLOCATE TempCursor;
			END
		ELSE IF (@ActualORTrialRun = 1)
			BEGIN
				SELECT * FROM #FinalDataTable
			END

		DROP TABLE #FinalDataTable
		
	END TRY
	
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
END

GO

