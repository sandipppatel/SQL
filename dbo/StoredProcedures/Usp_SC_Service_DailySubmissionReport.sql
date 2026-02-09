

	 CREATE PROCEDURE [Usp_SC_Service_DailySubmissionReport]          
/*          
Author  : Shailesh Desai           
Created ON. : 04/08/2025          
Description : Summery Report of Daily Submission............          
Parameter : EXec [Usp_Service_DailySubmissionReport]         
*/         
        
AS          
BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
             -- Hired Record    
             SELECT Client.ClientName AS 'Client Name',    
                    RM.RequirementCode AS 'Job Code',    
                    JTM.JobTitleText AS 'Job Title',    
                    CM.FirstName+' '+ISNULL(CM.LastName, '') AS 'Candidate'     ,    
                    --,um.DisplayUserName AS 'By'    
                    'By' =    
             (    
                 SELECT TOP 1 um.DisplayUserName    
                 FROM MultipleSelection mss WITH (NOLOCK)    
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON mss.UserID = um.UserID    
                 WHERE Mss.SelectionID = S.SelectionID    
                       AND mss.ActionTaken = 3    
             ),    
                    CONVERT( VARCHAR(15), S.SelectionDate, 101) AS 'Date',    
                    AM.ActionName 'Currently On',    
                    ISNULL(CCTxn.ClientContactName, '') AS 'VM Manager',    
                    ISNULL(CCTxn.ContactNumber, '') AS 'VM Contact',    
                    Client.ClientAccountTypeID    
             FROM Selection S WITH (NOLOCK)    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
                  INNER JOIN ClientMaster Client WITH (NOLOCK) ON Client.ClientID = RM.ClientID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN ClientContactTxn CCTxn WITH (NOLOCK) ON CCTxn.ClientContactTxnID = RVM.ClientContactTxnID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID    
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID    
                  INNER JOIN MultipleSelection Ms WITH (NOLOCK) ON Ms.SelectionID = S.SelectionID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = Ms.UserID    
                  INNER JOIN OfferAcceptedTXN oaTxn WITH (NOLOCK) ON oaTxn.MultipleSelectionID = Ms.MultipleSelectionID    
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oaTxn.OfferAcceptedID    
             WHERE SS.ActionID = 7    
                   AND Ms.ActionTaken = 7    
                   AND OAM.HiringStatusID IN(1, 2)    
                  AND DATEDIFF(day, OAM.CreatedDate, GETDATE()) = 0    
      AND RM.CompanyID = 14  
      AND RM.ClientID<>110;     
    
             -- Interview Record    
             SELECT Client.ClientName AS 'Client Name',    
                    RM.RequirementCode AS 'Job Code',    
                    JTM.JobTitleText AS 'Job Title',    
                    CM.FirstName+' '+ISNULL(CM.LastName, '') AS 'Candidate'     ,    
                    --,um.DisplayUserName AS 'By'    
                    'By' =    
             (    
                 SELECT TOP 1 um.DisplayUserName    
                 FROM MultipleSelection mss WITH (NOLOCK)    
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON mss.UserID = um.UserID    
                 WHERE Mss.SelectionID = S.SelectionID    
                       AND mss.ActionTaken = 3    
             ),    
                    CONVERT( VARCHAR(15), S.SelectionDate, 101) AS 'Date',    
                    AM.ActionName 'Currently On',    
                    ISNULL(CCTxn.ClientContactName, '') AS 'VM Manager',    
                    ISNULL(CCTxn.ContactNumber, '') AS 'VM Contact',    
                    IRM.InterviewResultText AS 'Status',    
                    Client.ClientAccountTypeID    
             FROM Selection S WITH (NOLOCK)    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
                  INNER JOIN ClientMaster Client WITH (NOLOCK) ON Client.ClientID = RM.ClientID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN ClientContactTxn CCTxn WITH (NOLOCK) ON CCTxn.ClientContactTxnID = RVM.ClientContactTxnID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID    
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID    
                  INNER JOIN MultipleSelection Ms WITH (NOLOCK) ON Ms.SelectionID = S.SelectionID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = Ms.UserID    
                  INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID    
                  INNER JOIN InterviewMaster IM WITH (NOLOCK) ON IM.InterviewID = iTxn.InterviewID    
                  INNER JOIN InterviewResultMaster IRM WITH (NOLOCK) ON IM.InterviewResultID = IRM.InterviewResultID    
             WHERE SS.ActionID = 5    
                   AND Ms.ActionTaken = 5    
                   AND DATEDIFF(day, IM.InterviewDateTime, GETDATE()) = 0    
       AND RM.CompanyID = 14  
       AND RM.ClientID<>110;    
    
             -- Submission Record    
             SELECT Client.ClientName AS 'Client Name',    
                    RM.RequirementCode AS 'Job Code',    
                    JTM.JobTitleText AS 'Job Title',    
                    CM.FirstName+' '+ISNULL(CM.LastName, '') AS 'Candidate',    
                    um.DisplayUserName AS 'By',    
                    CONVERT( VARCHAR(15), S.SelectionDate, 101) AS 'Date',    
                    CASE    
                        WHEN sm.SubmissionStatus = 1    
                        THEN 'Ready to Submit'    
                        ELSE 'Submitted'    
                    END AS 'Currently On',    
                    ISNULL(CCTxn.ClientContactName, '') AS 'VM Manager',    
                    ISNULL(CCTxn.ContactNumber, '') AS 'VM Contact',    
                    Client.ClientAccountTypeID    
             FROM Selection S WITH (NOLOCK)    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
                  INNER JOIN ClientMaster Client WITH (NOLOCK) ON Client.ClientID = RM.ClientID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN ClientContactTxn CCTxn WITH (NOLOCK) ON CCTxn.ClientContactTxnID = RVM.ClientContactTxnID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID    
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID    
                  INNER JOIN MultipleSelection Ms WITH (NOLOCK) ON Ms.SelectionID = S.SelectionID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = Ms.UserID    
                  INNER JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID = Ms.MultipleSelectionID    
                  INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID    
             WHERE SS.ActionID >= 3    
                   AND sm.SubmissionStatus = 2    
                   AND Ms.ActionTaken = 3    
                   AND DATEDIFF(day, Ms.ActionTakenDate, GETDATE()) = 0    
       AND RM.CompanyID = 14  
       AND RM.ClientID<>110;    
       
             -- Terminate Record    
             SELECT ClientName AS 'Client Name',    
                    RM.RequirementCode AS 'Job Code',    
                    JTM.JobTitleText AS 'Job Title',    
                    CM.FirstName+' '+ISNULL(CM.LastName, '') AS 'Candidate',    
                    StartDate = CONVERT( VARCHAR(15), E.EmploymentStartDate, 101),    
                    EndDate = CONVERT(   VARCHAR(15), enddate.EmploymentExpectedEndDate, 101),    
                    EPSD.ProjectStatusComment,    
                    AccountManager = AM.DisplayUserName,    
                    TeamLead = TL.DisplayUserName,    
                    CLI.ClientAccountTypeID    
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)    
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID    
                                                                   AND MS.ActionTaken = 7    
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID    
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager    
                  LEFT OUTER JOIN UserMaster TL WITH (NOLOCK) ON TL.UserID = RUT.TeamLead    
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN    
             (    
                 SELECT EmploymentOATXNID,    
                        EmploymentExpectedEndDate,    
                        RANK() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
                 FROM EmploymentEnd    
             ) enddate ON enddate.EmploymentOATXNID = eoTxn.EmploymentOATXNID    
                          AND destrank = 1    
             WHERE EPSD.EmploymentProjectStatusMasterID NOT IN(1, 9, 11, 12, 13)    
                   AND DATEDIFF(day, ISNULL(enddate.EmploymentExpectedEndDate, E.ModifiedDate), GETDATE()) = 0   
       AND RM.CompanyID = 14  
       AND RM.ClientID<>110;    
    
    
             -- Offer Received Record    
             SELECT Client.ClientName AS 'Client Name',    
                    RM.RequirementCode AS 'Job Code',    
                    JTM.JobTitleText AS 'Job Title',    
                    CM.FirstName+' '+ISNULL(CM.LastName, '') AS 'Candidate'     ,    
                    --,um.DisplayUserName AS 'By'    
                    'By' =    
             (    
                 SELECT TOP 1 um.DisplayUserName    
                 FROM MultipleSelection mss WITH (NOLOCK)    
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON mss.UserID = um.UserID    
                 WHERE Mss.SelectionID = S.SelectionID    
                       AND mss.ActionTaken = 3    
             ),    
                    CONVERT( VARCHAR(15), S.SelectionDate, 101) AS 'Date',    
                    AM.ActionName 'Currently On',    
                    ISNULL(CCTxn.ClientContactName, '') AS 'VM Manager',    
                    ISNULL(CCTxn.ContactNumber, '') AS 'VM Contact',    
                    Client.ClientAccountTypeID    
             FROM Selection S WITH (NOLOCK)    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
                  INNER JOIN ClientMaster Client WITH (NOLOCK) ON Client.ClientID = RM.ClientID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN ClientContactTxn CCTxn WITH (NOLOCK) ON CCTxn.ClientContactTxnID = RVM.ClientContactTxnID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID    
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID    
                  INNER JOIN MultipleSelection Ms WITH (NOLOCK) ON Ms.SelectionID = S.SelectionID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = Ms.UserID    
             WHERE MS.ActionTaken = 6    
                   AND (Ss.ActionID NOT IN(8, 9, 10))    
                  AND DATEDIFF(day, Ms.ActionTakenDate, GETDATE()) = 0    
      AND RM.CompanyID = 14  
      AND RM.ClientID<>110;         
    
             -- Not Hired Record    
    
             SELECT ClientName AS 'Client Name',    
                    RM.RequirementCode AS 'Job Code',    
                    JT.JobTitleText AS 'Job Title',    
                    CM.FirstName+' '+ISNULL(CM.LastName, '') AS 'Candidate',    
                    StartDate = CONVERT( VARCHAR(15), OAM.OfferAcceptedStartDate, 101),    
                    EndDate = CONVERT(   VARCHAR(15), OAM.OfferAcceptedEndDate, 101),    
                    OAM.Comment,    
                    ISNULL(CCT.ClientContactName, '') AS 'VM Manager',    
                    AccountManager = AM.DisplayUserName,    
                    TeamLead = TL.DisplayUserName,    
                    CLI.ClientAccountTypeID    
             FROM OfferAcceptedMaster OAM WITH (NOLOCK)    
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedID = oam.OfferAcceptedID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID    
                                                                   AND MS.ActionTaken = 7    
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID    
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID    
                  LEFT OUTER JOIN JobTitleMaster JT WITH (NOLOCK) -- By Nehal    
                  ON RM.JobTitleID = JT.JobTitleID    
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager    
                  LEFT OUTER JOIN UserMaster TL WITH (NOLOCK) ON TL.UserID = RUT.TeamLead    
             WHERE oam.HiringStatusID = 3    
                   AND DATEDIFF(day, OAM.OfferAcceptedEndDate, GETDATE()) = 0   
       AND RM.CompanyID = 14  
       AND RM.ClientID<>110;    
    
       -- Starts Record    
    SELECT Client.ClientName AS 'Client Name'    
     ,RM.RequirementCode AS 'Job Code'    
     ,JTM.JobTitleText AS 'Job Title'    
     ,CM.FirstName + ' ' + isnull(CM.LastName, '') AS 'Candidate'    
     --,um.DisplayUserName AS 'By'    
     ,'By' = (SELECT TOP 1 um.DisplayUserName from MultipleSelection mss  WITH (NOLOCK)    
        INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID      
        WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3)     
    
     --,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'    
     ,convert(VARCHAR(15),OAM.OfferAcceptedStartDate, 101) AS 'Date'    
     ,AM.ActionName 'Currently On'    
     ,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'    
     ,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'    
     ,Client.ClientAccountTypeID    
    FROM Selection S WITH(NOLOCK)    
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID    
    INNER JOIN ClientMaster Client WITH(NOLOCK) ON Client.ClientID = RM.ClientID    
    INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
    LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN ClientContactTxn CCTxn WITH(NOLOCK) ON CCTxn.ClientContactTxnID = RVM.ClientContactTxnID    
    INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID    
    INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID    
    INNER JOIN ActionMaster AM WITH(NOLOCK) ON AM.ActionID = SS.ActionID    
    INNER JOIN MultipleSelection Ms WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID    
    INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = Ms.UserID    
    INNER JOIN OfferAcceptedTXN oaTxn WITH(NOLOCK) ON oaTxn.MultipleSelectionID = Ms.MultipleSelectionID    
    INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oaTxn.OfferAcceptedID    
    WHERE SS.ActionID = 7    
     AND Ms.ActionTaken = 7    
     AND OAM.HiringStatusID in (2)    
     AND DATEDIFF(day, OAM.OfferAcceptedStartDate, GETDATE()) = 0    
  AND RM.CompanyID = 14  
     AND RM.ClientID<>110     
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

