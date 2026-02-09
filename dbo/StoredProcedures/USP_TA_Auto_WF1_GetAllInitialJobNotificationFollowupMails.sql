CREATE PROCEDURE [USP_TA_Auto_WF1_GetAllInitialJobNotificationFollowupMails]
--===========================================================    
--Author  : Abhishek Dhoriya    
--Updated On : 01/01/2025   
--Description : Get All Initial Job Notification Followup Mails    
--Parameters : Exec [USP_TA_Auto_WF1_GetAllInitialJobNotificationFollowupMails] '02/13/2025'    
--===========================================================    
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                   Description  
1.         01-01-2025               Abhishek                    Created the Procedure For Power Automate Workflow 1 Requriment  
----------------------------------------------------------------------------------------------------  
*/ 
@StartDate  DATETIME = ''
AS
	BEGIN
		PRINT @StartDate
		IF @StartDate = ''
		  BEGIN
			SET @StartDate = GETDATE();
		   END
		PRINT @StartDate
		BEGIN
			SELECT 
				ETC.EmailToCandidateID, ISNULL(ETC.FromEmailID,'') AS FromEmailID, ISNULL(ETC.EmailTo,'') AS EmailTo, ISNULL(ETC.EmailSubject,'') AS EmailSubject, ISNULL(ETC.EmailBody,'') AS EmailBody, ISNULL(ETC.RequirementID,'') AS RequirementID, ISNULL(ETC.EmailSentDate,'') AS EmailSentDate, ISNULL(ETC.EmailSentTypeID,'') AS EmailSentTypeID,
				--'' AS PreviousEmailTemplateID , '' AS PreviousEmailTemplateSubject,
				ISNULL(ETCTXN.EmailToCandidateTxnID,'') AS EmailToCandidateTxnID, ISNULL(ETCTXN.CandidateID,'') AS CandidateID, 
				ISNULL(CM.FirstName,'')AS FirstName , ISNULL(CM.LastName,'') AS LastName,ISNULL(CM.Email,'') AS Email ,ISNULL(CM.Mobile,'') AS Mobile,
				/*ISNULL(ETCRF.EmailReadDate,'1900-01-01 00:00:00.000') AS EmailReadDate,*/ ETCRF.EmailReadDate, ISNULL(ETCRF.EmailToCandidateReadFlagID,'') AS EmailToCandidateReadFlagID, 
				ISNULL(JTM.JobtitleText,'') As RequirmentJobTitle,
				ISNULL(Concat (CTM.CityName,',', STM.StateShortName, ' ', ZCM.ZipCode),'') AS JobLocation,
				ISNULL(SM.StatusID,'') AS RequirementStatusID, ISNULL(SM.StatusName,'') AS RequirementStatusName, ISNULL(SM.StatusDescription,'') AS RequirementStatusDesc
			FROM EmailToCandidate ETC WITH (NOLOCK)
				LEFT JOIN EmailToCandidateTxn ETCTXN WITH (NOLOCK) ON ETC.EmailToCandidateID = ETCTXN.EmailToCandidateID
				LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON ETCTXN.CandidateID = CM.CandidateID
				LEFT JOIN EmailToCandidateReadFlag ETCRF WITH (NOLOCK) ON ETCTXN.EmailToCandidateTxnID = ETCRF. EmailToCandidateTxnID 
				LEFT JOIN RequirementStatusTxn RSTXN WITH (NOLOCK) on ETC.RequirementID = RSTXN.RequirementID  
				LEFT JOIN StatusMaster SM WITH (NOLOCK) ON RSTXN.StatusID = SM.StatusID
				LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON ETC.RequirementID = RM.RequirementID
				LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.RequirementID = JTM.JobTitleID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON ETC.RequirementID = RL.RequirementID
				LEFT JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
				LEFT JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZipcodeID = ZCM.ZipcodeID
				LEFT JOIN CityMaster CTM WITH (NOLOCK) ON ZCM.CityID = CTM.CityID
				LEFT JOIN StateMaster STM WITH (NOLOCK) ON CTM.StateID = STM.StateID
			WHERE 
				ETC.RequirementID IS NOT NULL
				AND ETC.EmailSentTypeID = 2-- 6
				AND ETC.EmailSentTypeID NOT IN (24,25,26,27)
				AND CM.FirstName <> ''
				AND CM.LastName <> ''
				AND CM.Email <> ''
				AND ETCTXN.EmailToCandidateTxnID IS NOT NULL
				AND ETC.EmailSentDate >= DATEADD(DAY,-365, @StartDate)
				--AND SM.StatusID NOT IN (2,3,17)
				AND SM.StatusID  IN (1,6,10,11)
				AND ETCTXN.CandidateID NOT IN (SELECT CandidateID FROM Beta_vw_FlagCandidateList)
				--ETCTXN.EmailToCandidateTxnID = '4564740'
				--AND EmailSubject Not Like 'Submission%'
				--AND ETC.EmailSentDate >= (CONVERT(DATETIME,'2024-12-29 11:29:58.157')) 
				--AND ETC.EmailSentDate <= (CONVERT(DATETIME,'2024-12-31 06:44:51.440'))
				--WHERE ETCTXN.CandidateID = '1317095' 
			ORDER BY ETC.EmailSentDate
			--FOR JSON PATH
		END
	END

GO

