


CREATE PROCEDURE [USP_TA_Auto_RWF3_SendJobInterestSurveyFollowUpMailToCandidate]
--===========================================================    
--Author  : Abhishek Dhoriya    
--Updated On : 03/01/2025   
--Description : Rangam Works Referral Flow Mail Content Per Candidate Notification Followup Mails    
--Parameters : Exec [USP_TA_Auto_RWF3_SendJobInterestSurveyFollowUpMailToCandidate] 1
--===========================================================    
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                   Description  
1.         03-01-2025               Abhishek                    Created the Procedure For Rangam Power Automate Workflow 3 -Job Interest Survey 
----------------------------------------------------------------------------------------------------  
*/ 
@ActualORTrialRun INT = 1
AS
BEGIN
	BEGIN TRY
		DECLARE @TenantID INT
		DECLARE @EmailSentTypeIDJobInterestSurveyInitial INT
		DECLARE @EmailSentTypeIDJobInterestSurveyReminder1 INT
		DECLARE @EmailSentTypeIDJobInterestSurveyReminder2 INT
		DECLARE @EmailSentTypeIDJobInterestSurveyReminder3 INT
		DECLARE @DurationFromCandidateRegistraionInDays INT
		DECLARE @DurationFromCandidateRegistraionInDays1 INT
		DECLARE @DurationFromCandidateRegistraionInDays2 INT
		DECLARE @DurationFromCandidateRegistraionInDays3 INT
		DECLARE @DurationFromCandidateRegistraionInDays4 INT
		DECLARE @EmailTitleJobInterestSurveyInitial NVARCHAR(MAX) 
		DECLARE @EmailTitleJobInterestSurveyReminder1 NVARCHAR(MAX) 
		DECLARE @EmailTitleJobInterestSurveyReminder2 NVARCHAR(MAX)
		DECLARE @EmailTitleJobInterestSurveyReminder3 NVARCHAR(MAX)

		DECLARE @SurveyMemberTypeID AS INT = 2
				,@SurveyMasterId AS INT = 18
				,@TotalQuestions INT = 0;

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
		SET @EmailSentTypeIDJobInterestSurveyInitial = 38
		SET @EmailSentTypeIDJobInterestSurveyReminder1 = 39
		SET @EmailSentTypeIDJobInterestSurveyReminder2 = 40
		SET @EmailSentTypeIDJobInterestSurveyReminder3 = 41
		SET @DurationFromCandidateRegistraionInDays = 3   -- (3 Days From First Login)
		SET @DurationFromCandidateRegistraionInDays1 = 5 -- (5 Days From First Login)
		SET @DurationFromCandidateRegistraionInDays2 = 10 -- (10 Days From First Login)
		SET @DurationFromCandidateRegistraionInDays3 = 15 -- (15 Days From First Login Recurring)
		SET @DurationFromCandidateRegistraionInDays4 = 30 -- (30 Days From First Login Recurring)
		SET @EmailTitleJobInterestSurveyInitial = 'Job Interest Survey - Initial'
		SET @EmailTitleJobInterestSurveyReminder1 = 'Job Interest Survey - Reminder 1'
		SET @EmailTitleJobInterestSurveyReminder2 = 'Job Interest Survey - Reminder 2'
		SET @EmailTitleJobInterestSurveyReminder3 = 'Job Interest Survey - Reminder 3'
		SET  @TotalQuestions = (SELECT 
									COUNT(sqm.SurveyQuestionMasterId)
								FROM SurveyQuestionMaster sqm WITH (NOLOCK)
									JOIN SurveySectionMaster ssm WITH (NOLOCK) ON sqm.SurveySectionMasterId = ssm.SurveySectionMasterId
								WHERE ssm.SurveyMasterID = @SurveyMasterId
									AND ssm.IsActive = 1
								)
		
		CREATE TABLE #CandidateJobIntrestSurveyResponseDetails(
			CandidateID INT
			,TotalQuestions INT
			,AnsweredQuestions INT
		)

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

		INSERT INTO #CandidateJobIntrestSurveyResponseDetails(
			CandidateID 
			,TotalQuestions 
			,AnsweredQuestions 
		)
		SELECT 
			SR.MemberId, 
			@TotalQuestions AS TotalQuestions, 
			COUNT(SRT.SurveyResponseTxnId) AS AnsweredQuestions
		FROM SurveyResponse SR WITH (NOLOCK)
			LEFT JOIN SurveyResponseTxn SRT WITH (NOLOCK) ON SR.SurveyResponseId = SRT.SurveyResponseId
		WHERE SR.SurveyMemberTypeID = @SurveyMemberTypeID
			AND SR.SurveyMasterID = @SurveyMasterId
		GROUP BY SR.SurveyResponseId, SR.MemberId
		HAVING COUNT(SRT.SurveyResponseTxnId) >0 AND @TotalQuestions <> COUNT(SRT.SurveyResponseTxnId);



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
			,@EmailSentTypeIDJobInterestSurveyInitial  AS EmailSentTypeID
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
			TXN.Title = @EmailTitleJobInterestSurveyInitial 
			AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) > @DurationFromCandidateRegistraionInDays)
			AND CMST.CandidateID IN(
				SELECT 
					DISTINCT
					CM.CandidateID AS CandidateID
					--,DATEDIFF(HOUR, CM.CreatedDate, GETDATE()) AS DurationFromRegistration
				--	,ETC.EmailSentTypeID
				FROM CandidateMaster CM 
					INNER JOIN CandidateLoginTxn CLTXN ON CM.CandidateID = CLTXN.CandidateID
					INNER JOIN #CandidateJobIntrestSurveyResponseDetails CJISRD ON CJISRD.CandidateID = CM.CandidateID
					LEFT JOIN (
								SELECT 
									ETCTXN.CandidateID, 
									MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
								FROM EmailToCandidateTxn ETCTXN 
									JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
								WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDJobInterestSurveyInitial, @EmailSentTypeIDJobInterestSurveyReminder1, @EmailSentTypeIDJobInterestSurveyReminder2, @EmailSentTypeIDJobInterestSurveyReminder3)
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
			,@EmailSentTypeIDJobInterestSurveyReminder1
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
			TXN.Title = @EmailTitleJobInterestSurveyReminder1
			AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE())> @DurationFromCandidateRegistraionInDays1)
			AND CMST.CandidateID IN(
			SELECT 
				DISTINCT
				CM.CandidateID AS CandidateID
				--,DATEDIFF(HOUR, CM.CreatedDate, GETDATE()) AS DurationFromRegistration
			--	,ETC.EmailSentTypeID
			FROM CandidateMaster CM 
				INNER JOIN CandidateLoginTxn CLTXN ON CM.CandidateID = CLTXN.CandidateID
				INNER JOIN #CandidateJobIntrestSurveyResponseDetails CJISRD ON CJISRD.CandidateID = CM.CandidateID
				LEFT JOIN (
							SELECT 
								ETCTXN.CandidateID, 
								MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
							FROM EmailToCandidateTxn ETCTXN 
								JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
							WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDJobInterestSurveyInitial, @EmailSentTypeIDJobInterestSurveyReminder1, @EmailSentTypeIDJobInterestSurveyReminder2, @EmailSentTypeIDJobInterestSurveyReminder3)
							--WHERE ETCC.EmailSentTypeID IN (35,36,37)
							GROUP BY ETCTXN.CandidateID
						) ETC ON ETC.CandidateID = CM.CandidateID
			WHERE CM.CandidateID NOT IN (SELECT  CandidateID FROM CandidateSearchHistory)
				AND ETC.EmailSentTypeID IS NOT NULL
				AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30))
				AND  ETC.EmailSentTypeID IN (@EmailSentTypeIDJobInterestSurveyInitial)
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
			,@EmailSentTypeIDJobInterestSurveyReminder2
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
			TXN.Title = @EmailTitleJobInterestSurveyReminder2
			AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) > @DurationFromCandidateRegistraionInDays2)
			AND CMST.CandidateID IN(
			SELECT 
				DISTINCT
				CM.CandidateID AS CandidateID
				--,DATEDIFF(HOUR, CM.CreatedDate, GETDATE()) AS DurationFromRegistration
				--,ETC.EmailSentTypeID
			FROM CandidateMaster CM 
				INNER JOIN CandidateLoginTxn CLTXN ON CM.CandidateID = CLTXN.CandidateID
				INNER JOIN #CandidateJobIntrestSurveyResponseDetails CJISRD ON CJISRD.CandidateID = CM.CandidateID
				LEFT JOIN (
							SELECT 
								ETCTXN.CandidateID, 
								MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
							FROM EmailToCandidateTxn ETCTXN 
								JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
							WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDJobInterestSurveyInitial, @EmailSentTypeIDJobInterestSurveyReminder1, @EmailSentTypeIDJobInterestSurveyReminder2, @EmailSentTypeIDJobInterestSurveyReminder3)
							GROUP BY ETCTXN.CandidateID
						) ETC ON ETC.CandidateID = CM.CandidateID
			WHERE CM.CandidateID NOT IN (SELECT  CandidateID FROM CandidateSearchHistory)
				AND ETC.EmailSentTypeID IS NOT NULL
				AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30))
				AND  ETC.EmailSentTypeID IN (@EmailTitleJobInterestSurveyReminder1)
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
			,@EmailSentTypeIDJobInterestSurveyReminder3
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
			TXN.Title = @EmailTitleJobInterestSurveyReminder3
			AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) > @DurationFromCandidateRegistraionInDays3)
			AND CMST.CandidateID IN(
			SELECT 
				DISTINCT
				CM.CandidateID AS CandidateID
				--,DATEDIFF(HOUR, CM.CreatedDate, GETDATE()) AS DurationFromRegistration
				--,ETC.EmailSentTypeID
			FROM CandidateMaster CM 
				INNER JOIN CandidateLoginTxn CLTXN ON CM.CandidateID = CLTXN.CandidateID
				INNER JOIN #CandidateJobIntrestSurveyResponseDetails CJISRD ON CJISRD.CandidateID = CM.CandidateID
				LEFT JOIN (
							SELECT 
								ETCTXN.CandidateID, 
								MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
							FROM EmailToCandidateTxn ETCTXN 
								JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
							WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDJobInterestSurveyInitial, @EmailSentTypeIDJobInterestSurveyReminder1, @EmailSentTypeIDJobInterestSurveyReminder2,@EmailSentTypeIDJobInterestSurveyReminder3)
							GROUP BY ETCTXN.CandidateID
						) ETC ON ETC.CandidateID = CM.CandidateID
			WHERE CM.CandidateID NOT IN (SELECT  CandidateID FROM CandidateSearchHistory)
				AND ETC.EmailSentTypeID IS NOT NULL
				AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30))
				AND  ETC.EmailSentTypeID IN (@EmailSentTypeIDJobInterestSurveyReminder2)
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
			,@EmailSentTypeIDJobInterestSurveyReminder3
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
			TXN.Title = @EmailTitleJobInterestSurveyReminder3
			AND (DATEDIFF(DAY,CMST.CreatedDate, GETDATE()) > @DurationFromCandidateRegistraionInDays4)
			AND CMST.CandidateID IN(
			SELECT 
				DISTINCT
				CM.CandidateID AS CandidateID
				--,DATEDIFF(HOUR, CM.CreatedDate, GETDATE()) AS DurationFromRegistration
				--,ETC.EmailSentTypeID
			FROM CandidateMaster CM 
				INNER JOIN CandidateLoginTxn CLTXN ON CM.CandidateID = CLTXN.CandidateID
				INNER JOIN #CandidateJobIntrestSurveyResponseDetails CJISRD ON CJISRD.CandidateID = CM.CandidateID
				LEFT JOIN (
							SELECT 
								ETCTXN.CandidateID, 
								MAX(ETCC.EmailSentTypeID) AS EmailSentTypeID
							FROM EmailToCandidateTxn ETCTXN 
								JOIN EmailToCandidate ETCC ON ETCTXN.EmailToCandidateID = ETCC.EmailToCandidateID
							WHERE ETCC.EmailSentTypeID IN (@EmailSentTypeIDJobInterestSurveyInitial, @EmailSentTypeIDJobInterestSurveyReminder1, @EmailSentTypeIDJobInterestSurveyReminder2,@EmailSentTypeIDJobInterestSurveyReminder3)
							GROUP BY ETCTXN.CandidateID
						) ETC ON ETC.CandidateID = CM.CandidateID
			WHERE CM.CandidateID NOT IN (SELECT  CandidateID FROM CandidateSearchHistory)
				AND ETC.EmailSentTypeID IS NOT NULL
				AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30))
				AND  ETC.EmailSentTypeID IN (@EmailSentTypeIDJobInterestSurveyReminder3)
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

