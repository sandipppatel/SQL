CREATE PROCEDURE [Usp_Service_DailySubmissionReport]    
/*    
Author  : Haresh     
Created ON. : 20/08/2015    
Description : Summery Report of Daily Submission............    
Parameter : EXec [Usp_Service_DailySubmissionReport]   
*/   
/*            
----------------------------------------------------------------------------------------------------            
Update History :-            
----------------------------------------------------------------------------------------------------            
SrNo.     UpdatedDate     UpdatedBy           Description            
1.        20 Sept 2024    Vaibhavi Raval      Email From Deepali to highlight score column  
2.        4 Oct 2024      Vaibhavi Raval      https://intranet.rangam.com/CabMaster/Edit?feedbackId=10872 - added Req listing part  
*/    
AS    
BEGIN    
 BEGIN TRY    
      
  SET NOCOUNT ON    
    
    -- Hired Record    
    SELECT Client.ClientName AS 'Client Name'    
     ,RM.RequirementCode AS 'Job Code'    
     ,JTM.JobTitleText AS 'Job Title'    
     ,CM.FirstName + ' ' + isnull(CM.LastName, '') +  ' (Score: <b>' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)     
      where r.RequirementID = RM.RequirementID AND R.CandidateID = s.CandidateID       
      Order by r.Score desc),'-') + '</b>)'  AS 'Candidate'    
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
     AND OAM.HiringStatusID in (1,2)    
     AND DATEDIFF(day, OAM.CreatedDate, GETDATE()) = 0     
      AND RM.ClientID<>110    
    
    -- Interview Record    
    SELECT Client.ClientName AS 'Client Name'    
     ,RM.RequirementCode AS 'Job Code'    
     ,JTM.JobTitleText AS 'Job Title'    
     ,CM.FirstName + ' ' + isnull(CM.LastName, '')     
     + ' (Score: <b>' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)     
      where r.RequirementID = RM.RequirementID AND R.CandidateID = s.CandidateID       
      Order by r.Score desc),'-') + '</b>)'     
      AS 'Candidate'    
     --,um.DisplayUserName AS 'By'    
     ,'By' = (Select top 1 um.DisplayUserName from MultipleSelection mss  WITH (NOLOCK)    
      inner join UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID      
       where Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3)     
     ,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'    
     ,AM.ActionName 'Currently On'    
     ,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'    
     ,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'    
     ,IRM.InterviewResultText AS 'Status'    
     ,Client.ClientAccountTypeID    
    FROM Selection S  WITH(NOLOCK)    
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
    INNER JOIN InterviewTXN iTxn WITH(NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID    
    INNER JOIN InterviewMaster IM WITH(NOLOCK) ON IM.InterviewID = iTxn.InterviewID    
    INNER JOIN InterviewResultMaster IRM WITH(NOLOCK) ON IM.InterviewResultID = IRM.InterviewResultID    
    WHERE SS.ActionID = 5    
     AND Ms.ActionTaken = 5    
     AND DATEDIFF(day, IM.InterviewDateTime, GETDATE()) = 0    
      AND RM.ClientID<>110    
    -- Submission Record    
    SELECT Client.ClientName AS 'Client Name'    
     ,RM.RequirementCode AS 'Job Code'    
     ,JTM.JobTitleText AS 'Job Title'    
     ,CM.FirstName + ' ' + isnull(CM.LastName, '') + ' (Score: <b>' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)     
      where r.RequirementID = RM.RequirementID AND R.CandidateID = s.CandidateID       
      Order by r.Score desc),'-') + '</b>)' AS 'Candidate'    
     ,um.DisplayUserName AS 'By'    
     ,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'    
     ,CASE     
      WHEN sm.SubmissionStatus = 1    
       THEN 'Ready to Submit'    
      ELSE 'Submitted'    
      END AS 'Currently On'    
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
    INNER JOIN SubmissionTXN sTxn WITH(NOLOCK) ON sTxn.MultipleSelectionID = Ms.MultipleSelectionID    
    INNER JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID    
    WHERE SS.ActionID >= 3 and sm.SubmissionStatus=2    
     AND Ms.ActionTaken = 3    
     AND DATEDIFF(day, Ms.ActionTakenDate, GETDATE()) = 0    
    AND RM.ClientID<>110    
   -- Terminate Record    
   SELECT ClientName AS 'Client Name'    
     ,RM.RequirementCode AS 'Job Code'    
     ,JTM.JobTitleText AS 'Job Title'    
     ,CM.FirstName + ' ' + isnull(CM.LastName, '') + ' (Score: <b>' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)     
      where r.RequirementID = RM.RequirementID AND R.CandidateID = ss.CandidateID       
      Order by r.Score desc),'-') + '</b>)' AS 'Candidate'    
     ,StartDate=CONVERT(VARCHAR(15),E.EmploymentStartDate,101)    
     ,EndDate=CONVERT(VARCHAR(15),enddate.EmploymentExpectedEndDate,101)      
     ,EPSD.ProjectStatusComment    
     ,AccountManager=AM.DisplayUserName    
     ,TeamLead=TL.DisplayUserName    
     ,CLI.ClientAccountTypeID    
    FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)    
     INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID    
     INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=oTxn.MultipleSelectionID AND MS.ActionTaken=7    
     INNER JOIN Selection SS WITH(NOLOCK) ON SS.SelectionID=MS.SelectionID    
     INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=SS.CandidateID    
     INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=SS.RequirementID    
     INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
     INNER JOIN ClientMaster CLI WITH(NOLOCK) ON CLI.ClientID=RM.ClientID    
     LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID=RM.RequirementID    
     LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID=RVM.ClientContactTxnID    
     LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID=RM.RequirementID    
     LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID=RUT.AccountManager    
     LEFT OUTER JOIN UserMaster TL WITH (NOLOCK) ON TL.UserID=RUT.TeamLead    
     INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID    
     INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID    
     LEFT OUTER JOIN (    
        SELECT EmploymentOATXNID,EmploymentExpectedEndDate,    
         RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
         FROM EmploymentEnd    
        ) enddate ON enddate.EmploymentOATXNID = eoTxn.EmploymentOATXNID AND destrank=1           
    WHERE EPSD.EmploymentProjectStatusMasterID = 8    
     AND DATEDIFF(day, ISNULL(enddate.EmploymentExpectedEndDate,E.ModifiedDate), GETDATE()) = 0    
      AND RM.ClientID<>110    
    
    -- Offer Received Record    
   SELECT Client.ClientName AS 'Client Name'    
     ,RM.RequirementCode AS 'Job Code'    
     ,JTM.JobTitleText AS 'Job Title'    
     ,CM.FirstName + ' ' + isnull(CM.LastName, '') + ' (Score: <b>' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)     
      where r.RequirementID = RM.RequirementID AND R.CandidateID = s.CandidateID       
      Order by r.Score desc),'-') + '</b>)' AS 'Candidate'    
     --,um.DisplayUserName AS 'By'    
     ,'By' = (SELECT TOP 1 um.DisplayUserName from MultipleSelection mss  WITH (NOLOCK)    
        INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID      
        WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3)    
     ,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'    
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
    WHERE MS.ActionTaken = 6    
                      AND (Ss.ActionID NOT IN(8, 9, 10))    
     AND DATEDIFF(day, Ms.ActionTakenDate, GETDATE()) = 0         
      AND RM.ClientID<>110    
    
    -- Not Hired Record    
    
     SELECT ClientName AS 'Client Name'    
       ,RM.RequirementCode AS 'Job Code'    
       ,JT.JobTitleText AS 'Job Title'    
       ,CM.FirstName + ' ' + isnull(CM.LastName, '') + ' (Score: <b>' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)     
      where r.RequirementID = RM.RequirementID AND R.CandidateID = ss.CandidateID       
      Order by r.Score desc),'-') + '</b>)' AS 'Candidate'    
       ,StartDate=CONVERT(VARCHAR(15),OAM.OfferAcceptedStartDate,101)    
       ,EndDate=CONVERT(VARCHAR(15),OAM.OfferAcceptedEndDate,101)      
       ,OAM.Comment    
       ,ISNULL(CCT.ClientContactName, '') AS 'VM Manager'    
       ,AccountManager=AM.DisplayUserName    
       ,TeamLead=TL.DisplayUserName    
       ,CLI.ClientAccountTypeID         
      FROM OfferAcceptedMaster OAM WITH(NOLOCK)    
       INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)    
        ON oTxn.OfferAcceptedID=oam.OfferAcceptedID    
       INNER JOIN MultipleSelection MS WITH(NOLOCK)     
        ON MS.MultipleSelectionID=oTxn.MultipleSelectionID    
         AND MS.ActionTaken=7    
       INNER JOIN Selection SS WITH(NOLOCK)    
        ON SS.SelectionID=MS.SelectionID    
       INNER JOIN CandidateMaster CM WITH(NOLOCK)    
        ON CM.CandidateID=SS.CandidateID    
    
       INNER JOIN RequirementMaster RM WITH(NOLOCK)    
        ON RM.RequirementID=SS.RequirementID    
       INNER JOIN ClientMaster CLI WITH(NOLOCK)    
        ON CLI.ClientID=RM.ClientID    
       LEFT OUTER JOIN JobTitleMaster JT WITH (NOLOCK) -- By Nehal    
        ON RM.JobTitleID = JT.JobTitleID    
       LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)    
        ON RVM.RequirementID=RM.RequirementID    
       LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)    
        ON CCT.ClientContactTxnID=RVM.ClientContactTxnID    
       LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)    
        ON RUT.RequirementID=RM.RequirementID    
       LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)    
        ON AM.UserID=RUT.AccountManager    
       LEFT OUTER JOIN UserMaster TL WITH (NOLOCK)    
        ON TL.UserID=RUT.TeamLead    
          WHERE oam.HiringStatusID = 3    
           AND DATEDIFF(day, ms.ActionTakenDate, GETDATE()) = 0      
           AND RM.ClientID<>110     
         
     -- Starts Record    
    SELECT Client.ClientName AS 'Client Name'    
     ,RM.RequirementCode AS 'Job Code'    
     ,JTM.JobTitleText AS 'Job Title'    
     ,CM.FirstName + ' ' + isnull(CM.LastName, '') + ' (Score: <b>' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)     
      where r.RequirementID = RM.RequirementID AND R.CandidateID = s.CandidateID       
      Order by r.Score desc),'-') + '</b>)' AS 'Candidate'    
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
      AND RM.ClientID<>110     
     
   ---------   Requirement created  on current date.   
 SELECT TOP 20 AccountManager = UAM.DisplayUserName, SDM = USDM.DisplayUserName, ClientName as Client, RL.CountryName Country,    PositionsOpened as OpenPosition,  
  StatusName as [Status], ISNULL(RD.CreatedDate,RM.CreatedDate) as CreatedDate, CAT.CategoryName as Category ,msp.MSPName as MSP, Club.Clubname as Club  
        --INTO #Reqs 
		FROM  DBO.RequirementMaster RM WITH (NOLOCK)    
                INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID  
                LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID  
                LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager  
                LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead  
                LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID  
                LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID  
                LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID  
                LEFT OUTER JOIN MSPMaster msp With(NOLOCK) on msp.MSPMasterid = cm.MSPMasterid   
    LEFT OUTER JOIN CategoryMaster CAT With(NOLOCK) on CAT.CategoryId = RM.CategoryId  
    LEFT OUTER JOIN ClubMaster Club With(NOLOCK) on CAT.Clubid = Club.Clubid  
    LEFT OUTER JOIN vw_RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID  
  WHERE    --DATEDIFF(day, RM.CreatedDate, GETDATE()-150) = 0     AND
		YEAR(RM.CreatedDate) = 2024 AND
        RM.ClientID <> 110  
    
  -- END    
  --END    
    
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

