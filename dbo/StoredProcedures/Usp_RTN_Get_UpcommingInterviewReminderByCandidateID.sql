


CREATE PROCEDURE [Usp_RTN_Get_UpcommingInterviewReminderByCandidateID]
-- =============================================
-- Author:		Sandip Patel
-- Create date:	23/10/2018
-- Description:	Get Upcomming Interview Reminder By passing CandidateID.
-- EXEC [dbo].[Usp_RTN_Get_UpcommingInterviewReminderByCandidateID] 1360199
-- =============================================
-- Add the parameters for the stored procedure her
--DECLARE
@CandidateID INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
             IF EXISTS
             (
                 SELECT 1
                 FROM MultipleSelection ms WITH (NOLOCK)
                      INNER JOIN SingleSelection ss WITH (NOLOCK) ON ms.SelectionID = ss.SelectionID
                      INNER JOIN InterviewTXN IT WITH (NOLOCK) ON IT.MultipleSelectionID = Ms.MultipleSelectionID
                      INNER JOIN InterviewMaster IM WITH (NOLOCK) ON IM.InterviewID = it.InterviewID --inner join InterviewDetail ID with(Nolock) on ID.InterviewID = im.InterviewID
                      INNER JOIN Selection s WITH (NOLOCK) ON S.SelectionID = ss.SelectionID
                      INNER JOIN vw_CandidateBasicDetail cm WITH (NOLOCK) ON cm.CandidateID = s.CandidateID
                      INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
                      INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
                      INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = RL.AddressID
                      INNER JOIN vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) ON Zm.ZIPCodeID = am.ZIPCodeID
                      INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCm.ZIPCodeID = am.ZIPCodeID
                      INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
                      INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                      LEFT JOIN ClientHiringManagerMaster UM WITH (NOLOCK) ON um.ClientHiringManagerID = IM.ClientHiringManagerID
                      LEFT JOIN ClientHiringManagerContactTxn CHMT WITH (NOLOCK) ON UM.ClientHiringManagerID = CHMT.ClientHiringManagerID
                 WHERE ActionTaken = 5
                       AND ss.ActionID = 5
                       AND IM.InterviewResultID = 1
                       AND IM.InterviewAppeal = 2
                       AND IM.InterviewDateTime > GETDATE()
                       AND S.CandidateID = @CandidateID
             )
                 BEGIN
                     SELECT  
                     --cm.CandidateID,
                     cm.CandidateName,
                     --Ms.SelectionID,
                     cm.Mobile AS CandidatePhoneNo,
                     RM.RequirementID,
                     RM.RequirementCode AS JobCode,
                     --RM.SubjectLine,
                     CONCAT(zm.CityName, ', ', zm.StateShortName, ' ', zm.ZIPCode) RequirementLocation,
                     --zcm.Latitude,
                     --zcm.Longitude,
                     IM.InterviewDateTime,
                     CLM.ClientName,
                     JTM.JobTitleText, 
                     --, ID.ClientHiringManagerID, 
                     um.ClientHiringManagerName AS Manager				      ,--UM.Email AS ClientHiringManagerEmail 
                     EmailBody =
                     (
                         SELECT TOP 1 EmailBody
                         FROM EmailToCandidateTxn ETCT WITH (NOLOCK)
                              LEFT JOIN EmailToCandidate ETC WITH (NOLOCK) ON ETC.EmailToCandidateID = ETCT.EmailToCandidateID
                                                                              AND ETC.RequirementID = s.RequirementID
                         WHERE ETCT.CandidateID = s.CandidateID
                               AND (ETC.EmailSentTypeID = 3)
                         ORDER BY ETC.EMAILSENTDATE DESC
                     )					 ,
					 
                     --,dbo.udf_StripHTML(ETC.EmailBody) PlainText
                     RM.RequirementJobDescription,
                     RM.RequirementDuration,
                     CASE IM.InterviewType
                         WHEN 1 THEN 'Face to Face'
						 WHEN 2 THEN 'telephonic'
						 WHEN 3 THEN 'HireVue'
						 WHEN 4 THEN 'Skype'
                     END InterviewTypeText,
                     InterviewVenue =
                     (
                         SELECT TOP 1 AD.FullAddress
                         FROM vw_AddressDetail AD WITH (NOLOCK)
                         WHERE CHMT.AddressID = AD.AddressID
                     )
                     FROM MultipleSelection ms WITH (NOLOCK)
                          INNER JOIN SingleSelection ss WITH (NOLOCK) ON ms.SelectionID = ss.SelectionID
                          INNER JOIN InterviewTXN IT WITH (NOLOCK) ON IT.MultipleSelectionID = Ms.MultipleSelectionID
                          INNER JOIN InterviewMaster IM WITH (NOLOCK) ON IM.InterviewID = it.InterviewID --inner join InterviewDetail ID with(Nolock) on ID.InterviewID = im.InterviewID
                          INNER JOIN Selection s WITH (NOLOCK) ON S.SelectionID = ss.SelectionID
                          INNER JOIN vw_CandidateBasicDetail cm WITH (NOLOCK) ON cm.CandidateID = s.CandidateID
                          INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
                          INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
                          INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = RL.AddressID
                          INNER JOIN vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) ON Zm.ZIPCodeID = am.ZIPCodeID
                          INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCm.ZIPCodeID = am.ZIPCodeID
                          INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
                          INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                          LEFT JOIN ClientHiringManagerMaster UM WITH (NOLOCK) ON um.ClientHiringManagerID = IM.ClientHiringManagerID
                          LEFT JOIN ClientHiringManagerContactTxn CHMT WITH (NOLOCK) ON UM.ClientHiringManagerID = CHMT.ClientHiringManagerID
                     WHERE ActionTaken = 5
                           AND ss.ActionID = 5
                           AND IM.InterviewResultID = 1
                           AND IM.InterviewAppeal = 2
                           AND IM.InterviewDateTime > GETDATE()
                           AND S.CandidateID = @CandidateID;
                 END;
             ELSE
                 BEGIN
                     SELECT *
                     FROM DBO.UDF_GetSPStatusAndMessage(0, 207);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

