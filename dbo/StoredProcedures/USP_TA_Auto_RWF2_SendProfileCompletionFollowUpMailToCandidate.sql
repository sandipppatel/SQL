

CREATE PROCEDURE [USP_TA_Auto_RWF2_SendProfileCompletionFollowUpMailToCandidate]
--===========================================================    
--Author  : Abhishek Dhoriya    
--Updated On : 02/01/2025   
--Description : Rangam Works Referral Flow Mail Content Per Candidate Notification Followup Mails    
--Parameters : Exec [USP_TA_Auto_RWF2_SendProfileCompletionFollowUpMailToCandidate] 1
--===========================================================    
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                   Description  
1.         02-07-2025               Abhishek                    Created the Procedure For Rangam Power Automate Workflow 2 Profile Completion 
----------------------------------------------------------------------------------------------------  
*/ 
@ActualORTrialRun INT = 1
AS
	BEGIN
		BEGIN TRY
		DECLARE @EmailTitle as NVARCHAR(MAX)
		DECLARE @EmailTitle1 as NVARCHAR(MAX)
		DECLARE @EmailTitle2 as NVARCHAR(MAX)
		DECLARE @EmailTitle3 as NVARCHAR(MAX)
		DECLARE @TenantID INT
		DECLARE @EmailSentTypeIDCompleteProfileInitial INT
		DECLARE @EmailSentTypeIDCompleteProfileReminder1 INT
		DECLARE @EmailSentTypeIDCompleteProfileReminder2 INT
		DECLARE @EmailSentTypeIDCompleteProfileReminder3 INT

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
		SET @EmailTitle = 'Complete My Profile - Initial'
		SET @EmailTitle1 = 'Complete My Profile - Reminder 1'
		SET @EmailTitle2 = 'Complete My Profile - Reminder 2'
		SET @EmailTitle3 = 'Complete My Profile - Reminder 3'
		SET @EmailSentTypeIDCompleteProfileInitial = 31
		SET @EmailSentTypeIDCompleteProfileReminder1 = 32
		SET @EmailSentTypeIDCompleteProfileReminder2 = 33
		SET @EmailSentTypeIDCompleteProfileReminder3 = 34

		CREATE TABLE #TMPCandidateProfileCompletion 
		(
			ProfileCompletionPercentage INT
			,CandidateID INT
			,Email NVARCHAR(MAX)			
		)

		CREATE TABLE #TMPCandidateDetails	
		( 
			Email NVARCHAR(MAX)
			,EmailToCandidateID INT 
			,LastEmailSentTypeID INT 
			,LastEmailSentDate DateTime 
			,DurationFromLastSent INT 
			,CandidateID INT
		)

		CREATE TABLE #TMPFinalDataTable 
			(
				ProfileCompletionPercentage INT
				,CandidateID INT
				,Email NVARCHAR(MAX)
				,EmailToCandidateID INT 
				,LastEmailSentTypeID INT 
				,LastEmailSentDate DateTime 
				,DurationFromLastSent INT 
			
			)

		CREATE TABLE #FinalDataTable(
			--ID INT,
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
		);
		
		INSERT INTO #TMPCandidateProfileCompletion 
			(
				ProfileCompletionPercentage
				,CandidateID
				,Email
			)
		SELECT --TOP 1 
		DISTINCT
			PercComplete = (
				50 -- For registration 50%
				+ (CASE WHEN CR.CandidateID IS NOT NULL THEN 10 ELSE 0 END) -- For resume upload 10%
				+ (CASE WHEN (
				SELECT COUNT(SM1.SkillID) AS SkillCount
				FROM SkillMaster SM1 WITH (NOLOCK)
				CROSS APPLY (SELECT SkillID, SkillsID FROM SkillDetail WITH (NOLOCK) WHERE SkillID = SM1.SkillID) SD1
				CROSS APPLY (SELECT SkillsID, ResumeID FROM ResumeSkills WITH (NOLOCK) WHERE SkillsID = SD1.SkillsID) RS1
				CROSS APPLY (SELECT ResumeID, CandidateID FROM CandidateResume WITH (NOLOCK) WHERE ResumeID = RS1.ResumeID) CR1
				GROUP BY CR1.CandidateID
				HAVING CR1.CandidateID = CM.CandidateID) >= 3 THEN 25 ELSE 0 END) -- For more than 3 Skills 25%
				+ (CASE WHEN TXN.CandidateVoluntaryDisclosureTxnID IS NOT NULL THEN 15 ELSE 0 END) -- For Voluntary Disclosure 15%
			)
			,CM.CandidateID
			,CM.Email
		FROM CandidateMaster CM WITH (NOLOCK)
			LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CM.CandidateID = CR.CandidateID
			LEFT JOIN CandidateVoluntaryDisclosureTxn TXN ON CM.CandidateID = TXN.CandidateID
		WHERE CM.CandidateID NOT IN (
				SELECT CandidateID FROM CandidateFlag WHERE FlagID IN (4, 8, 14, 30)) 
			
		INSERT INTO #TMPCandidateDetails 
			(
				Email
				,EmailToCandidateID 
				,LastEmailSentTypeID 
				,LastEmailSentDate 
				,DurationFromLastSent 
				,CandidateID 
			)
		SELECT
			ETC.EmailTo
			,ETC.EmailToCandidateID
			,ETC.EmailSentTypeID
			,ETC.EmailSentDate 
			,DATEDIFF(HOUR,ETC.EmailSentDate,GETDATE()) AS HoursSinceLastSent
			,ETCTXN.CandidateID
		FROM EmailToCandidate ETC WITH (NOLOCK) 
			LEFT JOIN EmailToCandidateTxn ETCTXN  WITH (NOLOCK) 
			ON ETC.EmailToCandidateID = ETCTXN.EmailToCandidateID  
		WHERE ETC.EmailSentTypeID IN (@EmailSentTypeIDCompleteProfileInitial,@EmailSentTypeIDCompleteProfileReminder1,@EmailSentTypeIDCompleteProfileReminder2,@EmailSentTypeIDCompleteProfileReminder3) ORDER BY ETC.EmailSentDate

		INSERT INTO #TMPFinalDataTable 
			(
				ProfileCompletionPercentage 
				,CandidateID 
				,Email
				,EmailToCandidateID 
				,LastEmailSentTypeID 
				,LastEmailSentDate 
				,DurationFromLastSent 
			
			)
			SELECT 
				TPC.ProfileCompletionPercentage 
				,TPC.CandidateID 
				,TPC.Email
				,TCD.EmailToCandidateID 
				,TCD.LastEmailSentTypeID 
				,TCD.LastEmailSentDate 
				,TCD.DurationFromLastSent
			FROM 
				#TMPCandidateProfileCompletion TPC  WITH (NOLOCK) 
				LEFT JOIN  #TMPCandidateDetails TCD  WITH (NOLOCK)  ON TPC.CandidateID = TCD.CandidateID AND TPC.Email = TCD.Email 
				WHERE TPC.ProfileCompletionPercentage <> 100 
				AND (TCD.LastEmailSentTypeID IS NULL) OR 
				( TCD.LastEmailSentTypeID IS NOT NULL AND TCD.EmailToCandidateID IN (SELECT MAX(EmailToCandidateID) FROM #TMPCandidateDetails GROUP BY (CandidateID) ))
	----------------------------------------
		
		INSERT INTO
			#FinalDataTable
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
			)
		SELECT
			1 AS EmailFromID
			,LOWER(CM.Email) AS Email
			,TXN.Subject AS Subject
			,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(TXN.Body, '#CandidateFirstName#', CM.FirstName)) AS EmailBody
			,@EmailSentTypeIDCompleteProfileInitial AS EmailSentTypeID
			,TFD.CandidateID
			,NULL AS RequirementID
			,1 AS CompanyID
			,1 AS UserTypeID
			,0 AS IsSecureEmail
		FROM 
			#TMPFinalDataTable TFD  WITH (NOLOCK) 
			LEFT JOIN (SELECT MIN( CL.LoginTimeStamp) AS LoginTimeStamp , CL.CandidateID FROM CandidateLoginTxn CL GROUP By CandidateID)QRY ON TFD.CandidateID = QRY.CandidateID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) ON TFD.CandidateID = CM.CandidateID
			INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
			INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
			INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
		WHERE 
			TXN.Title = @EmailTitle 
			AND ProfileCompletionPercentage <> 100
			AND TFD.LastEmailSentTypeID IS NULL
		
		INSERT INTO
			#FinalDataTable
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
			)
		SELECT
			1 AS EmailFromID
			,LOWER(CM.Email) AS Email
			,TXN.Subject AS Subject
			,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(REPLACE(TXN.Body,'#PercentageComplete#',dbo.UDF_SC_GetCandidateProfileCompletePercentage(CM.CandidateID)), '#CandidateFirstName#', CM.FirstName)) AS EmailBody
			,@EmailSentTypeIDCompleteProfileReminder1 AS EmailSentTypeID
			,TFD.CandidateID
			,NULL AS RequirementID
			,1 AS CompanyID
			,1 AS UserTypeID
			,0 AS IsSecureEmail
		FROM 
			#TMPFinalDataTable TFD  WITH (NOLOCK) 
			--LEFT JOIN  #TMPCandidateDetails TCD  WITH (NOLOCK)  ON TPC.CandidateID = TCD.CandidateID
			LEFT JOIN (SELECT MIN( CL.LoginTimeStamp) AS LoginTimeStamp , CL.CandidateID FROM CandidateLoginTxn CL GROUP By CandidateID)QRY ON TFD.CandidateID = QRY.CandidateID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) ON TFD.CandidateID = CM.CandidateID
			INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
			INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
			INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
		WHERE 
			TXN.Title = @EmailTitle1 
			AND ProfileCompletionPercentage <> 100
			AND TFD.LastEmailSentTypeID IN (@EmailSentTypeIDCompleteProfileInitial)
			AND TFD.DurationFromLastSent >  48 
		
		INSERT INTO
			#FinalDataTable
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
			)
		SELECT 
			1 AS EmailFromID
			,LOWER(TFD.Email) AS Email
			,TXN.Subject AS Subject
			,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(TXN.Body, '#CandidateFirstName#', CM.FirstName)) AS EmailBody
			,@EmailSentTypeIDCompleteProfileReminder2 AS EmailSentTypeID
			,TFD.CandidateID
			,NULL AS RequirementID
			,1 AS CompanyID
			,1 AS UserTypeID
			,0 AS IsSecureEmail
		FROM 
			#TMPFinalDataTable TFD  WITH (NOLOCK) 
			LEFT JOIN (SELECT MIN( CL.LoginTimeStamp) AS LoginTimeStamp , CL.CandidateID FROM CandidateLoginTxn CL GROUP By CandidateID)QRY ON TFD.CandidateID = QRY.CandidateID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) ON TFD.CandidateID = CM.CandidateID
			INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
			INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
			INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
		WHERE 
			TXN.Title = @EmailTitle2 
			AND ProfileCompletionPercentage <> 100
			AND TFD.LastEmailSentTypeID IN (@EmailSentTypeIDCompleteProfileReminder1)
			AND TFD.DurationFromLastSent > 72
		
		INSERT INTO
			#FinalDataTable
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
			)
		SELECT
			1 AS EmailFromID
			,LOWER(CM.Email) AS Email
			,TXN.Subject AS Subject
			,REPLACE(LTXN.Layout, '#RENDER-BODY#', REPLACE(TXN.Body, '#CandidateFirstName#', CM.FirstName)) AS EmailBody
			,@EmailSentTypeIDCompleteProfileReminder3 AS EmailSentTypeID
			,TFD.CandidateID
			,NULL AS RequirementID
			,1 AS CompanyID
			,1 AS UserTypeID
			,0 AS IsSecureEmail
		FROM 
			#TMPFinalDataTable TFD  WITH (NOLOCK) 
			LEFT JOIN (SELECT MIN( CL.LoginTimeStamp) AS LoginTimeStamp , CL.CandidateID FROM CandidateLoginTxn CL GROUP By CandidateID)QRY ON TFD.CandidateID = QRY.CandidateID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) ON TFD.CandidateID = CM.CandidateID
			INNER JOIN TenantMaster TM WITH (NOLOCK) ON TM.TenantMasterID = @TenantID
			INNER JOIN TenantTemplateTxn TXN WITH (NOLOCK) ON TM.TenantMasterID = TXN.TenantMasterID 
			INNER JOIN TenantTemplateLayoutTxn LTXN WITH (NOLOCK) ON TM.TenantMasterID = LTXN.TenantMasterID AND TXN.TenantTemplateLayoutTxnId = LTXN.TenantTemplateLayoutTxnId
		WHERE 
			TXN.Title = @EmailTitle3 
			AND ProfileCompletionPercentage <> 100
			AND TFD.LastEmailSentTypeID IN (@EmailSentTypeIDCompleteProfileReminder2)
			AND TFD.DurationFromLastSent > 120
			
		IF(@ActualORTrialRun = 0)
		BEGIN
			DECLARE TempCursor CURSOR FOR
		
			SELECT FromEmailID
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
			OPEN TempCursor;
			FETCH NEXT FROM TempCursor INTO @FromEmailID ,@EmailTo,@EmailSubject,@EmailBody,@EmailSentTypeID,@CandidateID,@RequirementID,@CompanyID,@UserTypeID,@IsSecureEmail;
			-- Loop through the rows
			WHILE @@FETCH_STATUS = 0
			BEGIN
				-- Execute the stored procedure for each row
				IF (@EmailBody IS NOT NULL AND @EmailSubject IS NOT NULL )
					BEGIN
						EXEC Usp_SC_IU_EmailToCandidate @FromEmailID ,@EmailTo,@EmailSubject,@EmailBody,@EmailSentTypeID,@CandidateID,@RequirementID,NULL , NULL,  NULL, NULL,NULL,0,@CompanyID,@UserTypeID,@IsSecureEmail,NULL,NULL,NULL;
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
			SELECT * FROM #TMPCandidateDetails
			SELECT * FROM #TMPCandidateProfileCompletion
			SELECT * FROM #TMPFinalDataTable
			SELECT * FROM #FinalDataTable
		END
		DROP TABLE #TMPCandidateDetails
		DROP TABLE #TMPCandidateProfileCompletion
		DROP TABLE #TMPFinalDataTable
		DROP TABLE #FinalDataTable
		
		END TRY
		BEGIN CATCH
			EXEC dbo.uspErrorHandling;
		END CATCH;
	END

GO

