CREATE PROCEDURE [dbo].[Usp_Service_DailySubmissionReport_New]       
/*      
Author  : Sandip Patel      
Created ON. : 2024-10-03    
Description : Summery Report of Daily Submission............      
Parameter : EXec [Usp_Service_DailySubmissionReport_New]    
           
----------------------------------------------------------------------------------------------------              
Update History :-              
----------------------------------------------------------------------------------------------------              
SrNo.     UpdatedDate     UpdatedBy           Description              
1.        20 Sept 2024    Vaibhavi Raval      Email From Deepali to highlight score column    
2.    12 Nov 2024     Sandip Patel    It's copy of Usp_Service_DailySubmissionReport and created for Nish's request to add requirements on top    
3.    06 Mar 2025     Shailesh Desai   Adding Requirement and Candidate Link For SourcePros  
*/      
AS      
BEGIN      
 BEGIN TRY      
       
  SET NOCOUNT ON      
 DECLARE @StartDate Datetime =  Getdate()    
 DECLARE @EndDate Datetime = Getdate()    
   
    IF OBJECT_ID('Tempdb..#Reqs') IS NOT NULL    
  BEGIN    
   DROP TABLE #Reqs;    
  END    
   
 DECLARE @SiteUrl VARCHAR(255)  
 SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText=' SiteURL' AND CompanyID = 1   
  
 ---------   Requirement created  on current date.    
 SELECT AccountManager = UAM.DisplayUserName, SDM = USDM.DisplayUserName, ClientName as Client, RL.CountryName Country,    PositionsOpened as OpenPosition,    
  StatusName as [Status], ISNULL(RD.CreatedDate,RM.CreatedDate) as CreatedDate, CAT.CategoryName as Category ,msp.MSPName as MSP, Club.Clubname as Club    
        INTO #Reqs FROM  DBO.RequirementMaster RM WITH (NOLOCK)      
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
  WHERE  CAST( RM.CreatedDate  as date) between cast( @StartDate as date)  and cast( @EndDate as date)    
       AND RM.ClientID <> 110    
     --AND RM.CountryID not in (1,2,6,4,33,34,35)    
   
   
   
   
   IF OBJECT_ID('Tempdb..#Hires') IS NOT NULL    
  BEGIN    
   DROP TABLE #Hires;    
  END    
   
    -- Hired Record      
    SELECT Client.ClientName AS 'Client Name'      
     ,'<a href="' + @SiteURL + '/Requirement/Details/' + LTRIM(RTRIM(STR(RM.RequirementID))) + '">' + RM.RequirementCode + '</a>'  AS 'Job Code'      
     ,JTM.JobTitleText AS 'Job Title'      
     ,'<a href="' + @SiteUrl +'/Candidate/Details/'+ltrim(rtrim(str(CM.CandidateID))) + '">' + CM.FirstName + ' ' + ISNULL(CM.LastName, '') + '</a>' 
	 + ' <b>(Score: ' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)      
      where r.RequirementID = RM.RequirementID AND R.CandidateID = s.CandidateID        
      Order by r.Score desc),'-') + '</b>)'  AS 'Candidate'      
     --,um.DisplayUserName AS 'By'      
     ,'User' = (SELECT TOP 1 um.DisplayUserName from MultipleSelection mss  WITH (NOLOCK)      
        INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID        
        WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3)      
     
     --,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'      
     ,convert(VARCHAR(15),OAM.OfferAcceptedStartDate, 101) AS 'Date'      
     ,AM.ActionName 'Status'      
     ,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'      
     ,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'      
         
  INTO #Hires    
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
     AND CAST(OAM.CreatedDate as date) between cast( @StartDate as date)  and cast( @EndDate as date)    
      AND RM.ClientID<>110    
   --AND RM.CountryID not in (1,2,6,4,33,34,35)    
     
   
   IF OBJECT_ID('Tempdb..#Interviews') IS NOT NULL    
  BEGIN    
   DROP TABLE #Interviews;    
  END    
    -- Interview Record      
    SELECT Client.ClientName AS 'Client Name'      
     ,'<a href="' + @SiteURL + '/Requirement/Details/' + LTRIM(RTRIM(STR(RM.RequirementID))) + '">' + RM.RequirementCode + '</a>' AS 'Job Code'      
     ,JTM.JobTitleText AS 'Job Title'      
     ,'<a href="' + @SiteUrl+'/Candidate/Details/'+ltrim(rtrim(str(CM.CandidateID))) + '">' + CM.FirstName + ' ' + ISNULL(CM.LastName, '') + '</a>'  
     + ' <b> (Score: ' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)      
      where r.RequirementID = RM.RequirementID AND R.CandidateID = s.CandidateID        
      Order by r.Score desc),'-') + '</b>)'      
      AS 'Candidate'      
     --,um.DisplayUserName AS 'By'      
     ,'User' = (Select top 1 um.DisplayUserName from MultipleSelection mss  WITH (NOLOCK)      
      inner join UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID        
       where Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3)      
     ,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'      
     ,AM.ActionName 'Status'      
     ,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'      
     ,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'      
     ,IRM.InterviewResultText AS 'Interview Status'      
  INTO #Interviews    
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
  AND CAST(IM.InterviewDateTime as date) between cast( @StartDate as date)  and cast( @EndDate as date)    
      AND RM.ClientID<>110    
   --AND RM.CountryID not in (1,2,6,4,33,34,35)    
   
   
   IF OBJECT_ID('Tempdb..#Submissions') IS NOT NULL    
  BEGIN    
   DROP TABLE #Submissions;    
  END    
    -- Submission Record      
    SELECT Client.ClientName AS 'Client Name'      
     ,'<a href="' + @SiteURL + '/Requirement/Details/' + LTRIM(RTRIM(STR(RM.RequirementID))) + '">' + RM.RequirementCode + '</a>' AS 'Job Code'      
     ,JTM.JobTitleText AS 'Job Title'      
     ,'<a href="' + @SiteUrl+'/Candidate/Details/'+ltrim(rtrim(str(CM.CandidateID))) + '">' + CM.FirstName + ' ' + ISNULL(CM.LastName, '') + '</a>' + ' <b> (Score:' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK
)      
      where r.RequirementID = RM.RequirementID AND R.CandidateID = s.CandidateID        
      Order by r.Score desc),'-') + '</b>)' AS 'Candidate'      
     ,um.DisplayUserName AS 'User'      
     ,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'      
     ,CASE      
      WHEN sm.SubmissionStatus = 1      
       THEN 'Ready to Submit'      
      ELSE 'Submitted'      
      END AS 'Status'      
     ,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'      
     ,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'      
  INTO #Submissions    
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
  AND CAST(Ms.ActionTakenDate as date) between cast( @StartDate as date)  and cast( @EndDate as date)    
    AND RM.ClientID<>110    
 --AND RM.CountryID not in (1,2,6,4,33,34,35)    
   
   
   IF OBJECT_ID('Tempdb..#Terminates') IS NOT NULL    
  BEGIN    
   DROP TABLE #Terminates;    
  END    
   -- Terminate Record      
   SELECT ClientName AS 'Client Name'      
     ,'<a href="' + @SiteURL + '/Requirement/Details/' + LTRIM(RTRIM(STR(RM.RequirementID))) + '">' + RM.RequirementCode + '</a>' AS 'Job Code'      
     ,JTM.JobTitleText AS 'Job Title'      
     ,'<a href="' + @SiteUrl+'/Candidate/Details/'+ltrim(rtrim(str(CM.CandidateID))) + '">' + CM.FirstName + ' ' + ISNULL(CM.LastName, '') 
	 + '</a>' + ' <b> (Score: ' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)      
      where r.RequirementID = RM.RequirementID AND R.CandidateID = ss.CandidateID        
      Order by r.Score desc),'-') + '</b>)' AS 'Candidate'      
     ,StartDate=CONVERT(VARCHAR(15),E.EmploymentStartDate,101)      
     ,EndDate=CONVERT(VARCHAR(15),enddate.EmploymentExpectedEndDate,101)        
     ,EPSD.ProjectStatusComment      
     ,AccountManager=AM.DisplayUserName      
     ,TeamLead=TL.DisplayUserName      
  INTO #Terminates    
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
  AND CAST(ISNULL(enddate.EmploymentExpectedEndDate,E.ModifiedDate) as date) between cast(@StartDate as date)  and cast( @EndDate as date)    
      AND RM.ClientID <> 110      
  --AND RM.CountryID not in (1,2,6,4,33,34,35)    
   
   
   
   IF OBJECT_ID('Tempdb..#OfferRcvs') IS NOT NULL    
  BEGIN    
   DROP TABLE #OfferRcvs;    
  END    
    -- Offer Received Record      
   SELECT Client.ClientName AS 'Client Name'      
     ,'<a href="' + @SiteURL + '/Requirement/Details/' + LTRIM(RTRIM(STR(RM.RequirementID))) + '">' + RM.RequirementCode + '</a>' AS 'Job Code'      
     ,JTM.JobTitleText AS 'Job Title'      
     ,'<a href="' + @SiteUrl+'/Candidate/Details/'+ltrim(rtrim(str(CM.CandidateID))) + '">' + CM.FirstName + ' ' + ISNULL(CM.LastName, '') + '</a>' 
	 + ' <b> (Score: ' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)      
      where r.RequirementID = RM.RequirementID AND R.CandidateID = s.CandidateID        
      Order by r.Score desc),'-') + '</b>)' AS 'Candidate'      
     --,um.DisplayUserName AS 'By'      
     ,'User' = (SELECT TOP 1 um.DisplayUserName from MultipleSelection mss  WITH (NOLOCK)      
        INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID        
        WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3)      
     ,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'      
     ,AM.ActionName 'Status'      
     ,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'      
     ,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'      
     ,Client.ClientAccountTypeID      
  INTO #OfferRcvs    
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
      AND CAST(Ms.ActionTakenDate as date) between cast(@StartDate as date)  and cast( @EndDate as date)    
      AND RM.ClientID<>110      
  --AND RM.CountryID not in (1,2,6,4,33,34,35)    
   
   
   IF OBJECT_ID('Tempdb..#NotHireds') IS NOT NULL    
  BEGIN    
   DROP TABLE #NotHireds;    
  END    
    -- Not Hired Record      
     
     SELECT ClientName AS 'Client Name'      
       ,'<a href="' + @SiteURL + '/Requirement/Details/' + LTRIM(RTRIM(STR(RM.RequirementID))) + '">' + RM.RequirementCode + '</a>' AS 'Job Code'      
       ,JT.JobTitleText AS 'Job Title'      
       ,'<a href="' + @SiteUrl+'/Candidate/Details/'+ltrim(rtrim(str(CM.CandidateID))) + '">' + CM.FirstName + ' ' + ISNULL(CM.LastName, '') + '</a>' 
	   + ' <b> (Score: ' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)      
      where r.RequirementID = RM.RequirementID AND R.CandidateID = ss.CandidateID        
      Order by r.Score desc),'-') + '</b>)' AS 'Candidate'      
    ,StartDate=CONVERT(VARCHAR(15),OAM.OfferAcceptedStartDate,101)      
       ,EndDate=CONVERT(VARCHAR(15),OAM.OfferAcceptedEndDate,101)        
       ,OAM.Comment      
       ,ISNULL(CCT.ClientContactName, '') AS 'VM Manager'      
       ,AccountManager=AM.DisplayUserName      
       ,TeamLead=TL.DisplayUserName      
       ,CLI.ClientAccountTypeID    
    INTO #NotHireds    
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
   AND CAST(Ms.ActionTakenDate as date) between cast(@StartDate as date)  and cast( @EndDate as date)    
           AND RM.ClientID<>110      
   --AND RM.CountryID not in (1,2,6,4,33,34,35)    
   
   
   
   IF OBJECT_ID('Tempdb..#Starts') IS NOT NULL    
  BEGIN    
   DROP TABLE #Starts;    
  END    
   
  
     -- Starts Record      
    SELECT Client.ClientName AS 'Client Name'      
     ,'<a href="' + @SiteURL + '/Requirement/Details/' + LTRIM(RTRIM(STR(RM.RequirementID))) + '">' + RM.RequirementCode + '</a>' AS 'Job Code'      
     ,JTM.JobTitleText AS 'Job Title'      
     ,'<a href="' + @SiteUrl+'/Candidate/Details/'+ltrim(rtrim(str(CM.CandidateID))) + '">' + CM.FirstName + ' ' + ISNULL(CM.LastName, '') 
	 + '</a>' + ' <b> (Score: ' + ISNULL((Select top 1 CAST(Round(Score, 0) as varchar(50))  from ResumeMatch R WITH(NOLOCK)      
      where r.RequirementID = RM.RequirementID AND R.CandidateID = s.CandidateID        
      Order by r.Score desc),'-') + '</b>)' AS 'Candidate'      
     --,um.DisplayUserName AS 'By'      
     ,'User' = (SELECT TOP 1 um.DisplayUserName from MultipleSelection mss  WITH (NOLOCK)      
        INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID        
        WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3)      
     
     --,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'      
     ,convert(VARCHAR(15),OAM.OfferAcceptedStartDate, 101) AS 'Date'      
     ,AM.ActionName 'Status'      
     ,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'      
     ,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'      
     ,Client.ClientAccountTypeID      
  INTO #Starts    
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
     AND CAST(OAM.OfferAcceptedStartDate as date) between cast(@StartDate as date)  and cast( @EndDate as date)    
      AND RM.ClientID<>110          
  --AND RM.CountryID not in (1,2,6,4,33,34,35)    
   
   
   
   
  ---------------------Start Email Generate -------------------------------------    
  ----Select * from #Reqs    
  DECLARE @SubjectLine VARCHAR(MAX)= '', @MarketingBody VARCHAR(MAX)= '', @FromEmailID INT= 0;    
        DECLARE @UName VARCHAR(50), @FromEmail VARCHAR(255), @CandidateEmailTo VARCHAR(255), @EmailToCandidateID INT  = 0, @TableStyle VARCHAR(max);    
     
  SELECT @MarketingBody = ViewContent, @SubjectLine =  ViewName    
     FROM ViewMaster TM WITH (NOLOCK)    
      WHERE TM.ViewID = 2671      
  --SELECT @MarketingBody = TemplateFile, @SubjectLine =  TemplateTitle    
  --   FROM TemplateMaster TM WITH (NOLOCK)    
  --    WHERE TM.TemplateID = 127    
   
   
    -----  TABLE Create for  Reqs    
    If EXISTS(Select 1 from #Reqs)    
    BEGIN    
     DECLARE @columnslist NVARCHAR (1000) = ''    
     DECLARE @headerlist NVARCHAR (1000) = ''    
     DECLARE @restOfQuery NVARCHAR (2000) = ''    
     DECLARE @DynTSQL NVARCHAR (4000) = N''    
     DECLARE @FROMPOS INT    
     DECLARE @SQLQuery NVARCHAR(3000) = 'Select * from #Reqs'    
   
     SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','    
     FROM    
      sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
   
     SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','    
     FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
     SET @columnslist = left (@columnslist, Len (@columnslist) - 1)    
     SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list    
     SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)    
     SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)    
     SET @columnslist = Replace (@columnslist, '),', ') as TD,')    
     SET @headerlist = Replace (@headerlist, '),', ') as th,')    
     SET @headerlist += ' as th'    
     SET @columnslist += ' as TD'    
     SET @DynTSQL = CONCAT (    
     'SELECT CONVERT(NVARCHAR(MAX), (SELECT      
      (SELECT '    
       ,@headerlist    
       , ' '    
       ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','    
       ,' ( SELECT '    
       ,  @columnslist    
      ,' '    
      ,@restOfQuery    
     ,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',    
     ' FOR XML PATH (''''), ROOT (''table'')))'    
       )    
   
       
     DECLARE @RSL TABLE(RSLstr Varchar(max))    
       
     INSERT INTO @RSL(RSLstr)    
     EXEC (@DynTSQL)    
   
       SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((SELECT REPLACE(REPLACE(REPLACE(RSLstr, '&lt;', '<'), '&gt;', '>'), '&amp;', '&') FROM @RSL),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')    
           ,'<th>','<th style="padding: 10px 20px;">')    
           ,'<td>','<td style="padding: 10px 20px;">')    
           ,'<thead><tr>','<tbody><tr style="background: #dfdfdf;color: #000000;">')    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Reqs#',@TableStyle)    
   
     SET  @MarketingBody = REPLACE(@MarketingBody,'#ReqsCount#', LTRIM(STR((Select Count(1) FROM #Reqs ))))    
   
   
   DROP TABLE #Reqs ----------------  DROP TEMP TABLE #Reqs    
   END    
   ELSE    
   BEGIN    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Reqs#','No data found...')    
     SET @MarketingBody = REPLACE(@MarketingBody,'#ReqsCount#', '0')    
   END    
     
       
   -----  TABLE Create for Hires    
   If EXISTS(Select 1 from #Hires)    
   BEGIN    
     SET @columnslist   = ''    
     SET @headerlist   = ''    
     SET @restOfQuery   = ''    
     SET @DynTSQL   = N''    
     SET @FROMPOS  = 0    
     SET @SQLQuery  = 'Select * from #Hires'    
   
     SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','    
     FROM    
      sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
   
     SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','    
     FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
     SET @columnslist = left (@columnslist, Len (@columnslist) - 1)    
     SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list    
     SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)    
     SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)    
     SET @columnslist = Replace (@columnslist, '),', ') as TD,')    
     SET @headerlist = Replace (@headerlist, '),', ') as th,')    
     SET @headerlist += ' as th'    
     SET @columnslist += ' as TD'    
     SET @DynTSQL = CONCAT (    
     'SELECT CONVERT(NVARCHAR(MAX), (SELECT      
      (SELECT '    
       ,@headerlist    
       , ' '    
       ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','    
       ,' ( SELECT '    
       ,  @columnslist    
      ,' '    
      ,@restOfQuery    
     ,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',    
     ' FOR XML PATH (''''), ROOT (''table'')))'    
       )    
   
       
     DELETE from @RSL      
       
     INSERT INTO @RSL(RSLstr)    
     EXEC (@DynTSQL)    
   
       SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((SELECT REPLACE(REPLACE(REPLACE(RSLstr, '&lt;', '<'), '&gt;', '>'), '&amp;', '&') FROM @RSL),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')    
           ,'<th>','<th style="padding: 10px 20px;">')    
           ,'<td>','<td style="padding: 10px 20px;">')    
           ,'<thead><tr>','<tbody><tr style="background: #dfdfdf;color: #000000;">')    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Hires#',@TableStyle)    
   
     SET  @MarketingBody = REPLACE(@MarketingBody,'#HiresCount#', LTRIM(STR((Select Count(1) FROM #Hires ))))    
   
   DROP TABLE #Hires    
   END    
   ELSE    
   BEGIN    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Hires#','No data found...')    
     SET @MarketingBody = REPLACE(@MarketingBody,'#HiresCount#', '0')    
   END    
   
   
   -----  TABLE Create for Interviews    
   If EXISTS(Select 1 from #Interviews)    
   BEGIN    
     SET @columnslist   = ''    
     SET @headerlist   = ''    
     SET @restOfQuery   = ''    
     SET @DynTSQL   = N''    
     SET @FROMPOS  = 0    
     SET @SQLQuery  = 'Select * from #Interviews'    
   
     SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','    
     FROM    
      sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
   
     SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','    
     FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
     SET @columnslist = left (@columnslist, Len (@columnslist) - 1)    
     SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list    
     SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)    
     SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)    
     SET @columnslist = Replace (@columnslist, '),', ') as TD,')    
     SET @headerlist = Replace (@headerlist, '),', ') as th,')    
     SET @headerlist += ' as th'    
     SET @columnslist += ' as TD'    
     SET @DynTSQL = CONCAT (    
     'SELECT CONVERT(NVARCHAR(MAX), (SELECT      
      (SELECT '    
       ,@headerlist    
       , ' '    
       ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','    
       ,' ( SELECT '    
       ,  @columnslist    
      ,' '    
      ,@restOfQuery    
     ,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',    
     ' FOR XML PATH (''''), ROOT (''table'')))'    
       )    
   
       
     DELETE from @RSL      
       
     INSERT INTO @RSL(RSLstr)    
     EXEC (@DynTSQL)    
   
       SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((SELECT REPLACE(REPLACE(REPLACE(RSLstr, '&lt;', '<'), '&gt;', '>'), '&amp;', '&') FROM @RSL),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')    
           ,'<th>','<th style="padding: 10px 20px;">')    
           ,'<td>','<td style="padding: 10px 20px;">')    
           ,'<thead><tr>','<tbody><tr style="background: #dfdfdf;color: #000000;">')    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Interview#',@TableStyle)    
   
     SET  @MarketingBody = REPLACE(@MarketingBody,'#InterviewsCount#', LTRIM(STR((Select Count(1) FROM #Interviews ))))    
   
   DROP TABLE #Interviews    
   END    
   ELSE    
   BEGIN    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Interview#','No data found...')    
     SET @MarketingBody = REPLACE(@MarketingBody,'#InterviewsCount#', '0')    
   END    
   
   
   
   -----  TABLE Create for Submissions    
   IF EXISTS(Select 1 from #Submissions)    
   BEGIN    
     SET @columnslist   = ''    
     SET @headerlist   = ''    
     SET @restOfQuery   = ''    
     SET @DynTSQL   = N''    
     SET @FROMPOS  = 0    
     SET @SQLQuery  = 'Select * from #Submissions'    
   
     SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','    
     FROM    
      sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
   
     SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','    
     FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
     SET @columnslist = left (@columnslist, Len (@columnslist) - 1)    
     SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list    
     SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)    
     SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)    
     SET @columnslist = Replace (@columnslist, '),', ') as TD,')    
     SET @headerlist = Replace (@headerlist, '),', ') as th,')    
     SET @headerlist += ' as th'    
     SET @columnslist += ' as TD'    
     SET @DynTSQL = CONCAT (    
     'SELECT CONVERT(NVARCHAR(MAX), (SELECT      
      (SELECT '    
       ,@headerlist    
       , ' '    
       ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','    
       ,' ( SELECT '    
       ,  @columnslist    
      ,' '    
      ,@restOfQuery    
     ,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',    
     ' FOR XML PATH (''''), ROOT (''table'')))'    
       )    
   
       
     DELETE from @RSL      
       
     INSERT INTO @RSL(RSLstr)    
     EXEC (@DynTSQL)    
   
       SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((SELECT REPLACE(REPLACE(REPLACE(RSLstr, '&lt;', '<'), '&gt;', '>'), '&amp;', '&') FROM @RSL),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')    
           ,'<th>','<th style="padding: 10px 20px;">')    
           ,'<td>','<td style="padding: 10px 20px;">')    
           ,'<thead><tr>','<tbody><tr style="background: #dfdfdf;color: #000000;">')    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Submission#',@TableStyle)    
   
     SET  @MarketingBody = REPLACE(@MarketingBody,'#SubmissionsCount#', LTRIM(STR((Select Count(1) FROM #Submissions ))))    
   DROP TABLE #Submissions    
   END    
   ELSE    
   BEGIN    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Submission#','No data found...')    
     SET @MarketingBody = REPLACE(@MarketingBody,'#SubmissionsCount#', '0')    
   END    
   
   
   
   -----  TABLE Create for Terminates    
   IF EXISTS(Select 1 from #Terminates)    
   BEGIN    
     SET @columnslist   = ''    
     SET @headerlist   = ''    
     SET @restOfQuery   = ''    
     SET @DynTSQL   = N''    
     SET @FROMPOS  = 0    
     SET @SQLQuery  = 'Select * from #Terminates'    
   
     SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','    
     FROM    
      sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
   
     SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','    
     FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
     SET @columnslist = left (@columnslist, Len (@columnslist) - 1)    
     SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list    
     SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)    
     SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)    
     SET @columnslist = Replace (@columnslist, '),', ') as TD,')    
     SET @headerlist = Replace (@headerlist, '),', ') as th,')    
     SET @headerlist += ' as th'    
     SET @columnslist += ' as TD'    
     SET @DynTSQL = CONCAT (    
     'SELECT CONVERT(NVARCHAR(MAX), (SELECT      
      (SELECT '    
       ,@headerlist    
       , ' '    
       ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','    
       ,' ( SELECT '    
       ,  @columnslist    
      ,' '    
      ,@restOfQuery    
     ,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',    
     ' FOR XML PATH (''''), ROOT (''table'')))'    
       )    
   
       
     DELETE from @RSL      
       
     INSERT INTO @RSL(RSLstr)    
     EXEC (@DynTSQL)    
   
       SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((SELECT REPLACE(REPLACE(REPLACE(RSLstr, '&lt;', '<'), '&gt;', '>'), '&amp;', '&') FROM @RSL),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')    
           ,'<th>','<th style="padding: 10px 20px;">')    
           ,'<td>','<td style="padding: 10px 20px;">')    
           ,'<thead><tr>','<tbody><tr style="background: #dfdfdf;color: #000000;">')    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Terminate#',@TableStyle)    
   
     SET  @MarketingBody = REPLACE(@MarketingBody,'#TerminationCount#', LTRIM(STR((Select Count(1) FROM #Terminates ))))    
   DROP TABLE #Terminates    
   END      
   ELSE    
   BEGIN    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Terminate#','No data found...')    
     SET @MarketingBody = REPLACE(@MarketingBody,'#TerminationCount#', '0')    
   END    
   
   
   -----  TABLE Create for OfferRecieved    
   IF Exists(select 1 from #OfferRcvs)    
   BEGIN    
     SET @columnslist   = ''    
     SET @headerlist   = ''    
     SET @restOfQuery   = ''    
     SET @DynTSQL   = N''    
     SET @FROMPOS  = 0    
     SET @SQLQuery  = 'Select * from #OfferRcvs'    
   
     SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','    
     FROM    
      sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
   
     SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','    
     FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
     SET @columnslist = left (@columnslist, Len (@columnslist) - 1)    
     SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list    
     SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)    
     SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)    
     SET @columnslist = Replace (@columnslist, '),', ') as TD,')    
     SET @headerlist = Replace (@headerlist, '),', ') as th,')    
     SET @headerlist += ' as th'    
     SET @columnslist += ' as TD'    
     SET @DynTSQL = CONCAT (    
     'SELECT CONVERT(NVARCHAR(MAX), (SELECT      
      (SELECT '    
       ,@headerlist    
       , ' '    
       ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','    
       ,' ( SELECT '    
       ,  @columnslist    
      ,' '    
      ,@restOfQuery    
     ,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',    
     ' FOR XML PATH (''''), ROOT (''table'')))'    
       )    
   
       
     DELETE from @RSL      
       
     INSERT INTO @RSL(RSLstr)    
     EXEC (@DynTSQL)    
   
       SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((SELECT REPLACE(REPLACE(REPLACE(RSLstr, '&lt;', '<'), '&gt;', '>'), '&amp;', '&') FROM @RSL),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')    
           ,'<th>','<th style="padding: 10px 20px;">')    
           ,'<td>','<td style="padding: 10px 20px;">')    
           ,'<thead><tr>','<tbody><tr style="background: #dfdfdf;color: #000000;">')    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_OfferRecieved#',@TableStyle)    
   
     SET  @MarketingBody = REPLACE(@MarketingBody,'#OfferReceivedCount#', LTRIM(STR((Select Count(1) FROM #OfferRcvs ))))    
   DROP TABLE #OfferRcvs    
   END    
   ELSE    
   BEGIN    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_OfferRecieved#','No data found...')    
     SET @MarketingBody = REPLACE(@MarketingBody,'#OfferReceivedCount#', '0')    
   END    
   
   
   -----  TABLE Create for Not Hireds    
   IF EXISTS(select 1 from #NotHireds)    
   BEGIN    
     SET @columnslist   = ''    
     SET @headerlist   = ''    
     SET @restOfQuery   = ''    
     SET @DynTSQL   = N''    
     SET @FROMPOS  = 0    
     SET @SQLQuery  = 'Select * from #NotHireds'    
   
     SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','    
     FROM    
      sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
   
     SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','    
     FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
     SET @columnslist = left (@columnslist, Len (@columnslist) - 1)    
     SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list    
     SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)    
     SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)    
     SET @columnslist = Replace (@columnslist, '),', ') as TD,')    
     SET @headerlist = Replace (@headerlist, '),', ') as th,')    
     SET @headerlist += ' as th'    
     SET @columnslist += ' as TD'    
     SET @DynTSQL = CONCAT (    
     'SELECT CONVERT(NVARCHAR(MAX), (SELECT      
      (SELECT '    
       ,@headerlist    
       , ' '    
       ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','    
       ,' ( SELECT '    
       ,  @columnslist    
      ,' '    
      ,@restOfQuery    
     ,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',    
     ' FOR XML PATH (''''), ROOT (''table'')))'    
       )    
   
       
     DELETE from @RSL      
       
     INSERT INTO @RSL(RSLstr)    
     EXEC (@DynTSQL)    
   
       SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((SELECT REPLACE(REPLACE(REPLACE(RSLstr, '&lt;', '<'), '&gt;', '>'), '&amp;', '&') FROM @RSL),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')    
           ,'<th>','<th style="padding: 10px 20px;">')    
           ,'<td>','<td style="padding: 10px 20px;">')    
           ,'<thead><tr>','<tbody><tr style="background: #dfdfdf;color: #000000;">')    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_NotHired#',@TableStyle)    
   
     SET  @MarketingBody = REPLACE(@MarketingBody,'#NotHiresCount#', LTRIM(STR((Select Count(1) FROM #NotHireds ))))    
   DROP TABLE #NotHireds    
   
   END    
   ELSE    
   BEGIN    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_NotHired#','No data found...')    
     SET @MarketingBody = REPLACE(@MarketingBody,'#NotHiresCount#', '0')    
   END    
   
   -----  TABLE Create for Starts    
   IF EXISTS(Select 1 from #Starts)    
   BEGIN    
     SET @columnslist   = ''    
     SET @headerlist   = ''    
     SET @restOfQuery   = ''    
     SET @DynTSQL   = N''    
     SET @FROMPOS  = 0    
     SET @SQLQuery  = 'Select * from #Starts'    
   
     SELECT  @headerlist += 'ISNULL (''' + NAME + ''',' + '''' + ' ' + '''' + ')' + ','    
     FROM    
      sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
   
     SELECT @columnslist += 'ISNULL ([' + NAME + '],' + '''' + ' ' + '''' + ')' + ','    
     FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0)    
   
     SET @columnslist = left (@columnslist, Len (@columnslist) - 1)    
     SET @headerlist = LEFT(@headerlist, LEN (@headerlist) - 1) -- trim the last comma from the list    
     SET @FROMPOS = CHARINDEX ('FROM', @SQLQuery, 1)    
     SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery) - @FROMPOS + 1)    
     SET @columnslist = Replace (@columnslist, '),', ') as TD,')    
     SET @headerlist = Replace (@headerlist, '),', ') as th,')    
     SET @headerlist += ' as th'    
     SET @columnslist += ' as TD'    
     SET @DynTSQL = CONCAT (    
     'SELECT CONVERT(NVARCHAR(MAX), (SELECT      
      (SELECT '    
       ,@headerlist    
       , ' '    
       ,' FOR XML RAW(''tr''), ELEMENTS, TYPE) AS ''thead'','    
       ,' ( SELECT '    
       ,  @columnslist    
      ,' '    
      ,@restOfQuery    
     ,' FOR XML RAW (''tr''), ELEMENTS, TYPE) AS ''tbody''',    
     ' FOR XML PATH (''''), ROOT (''table'')))'    
       )    
   
       
     DELETE from @RSL      
       
     INSERT INTO @RSL(RSLstr)    
     EXEC (@DynTSQL)    
   
       SET @TableStyle = REPLACE(REPLACE(REPLACE(REPLACE(ISNULL((SELECT REPLACE(REPLACE(REPLACE(RSLstr, '&lt;', '<'), '&gt;', '>'), '&amp;', '&') FROM @RSL),''),'<table>','<table border="1" style="text-align:left;font-family: Calibri,Arial,Helvetica,sans-serif;border-collapse: collapse; border: 1px solid #f5f5f5;"')    
           ,'<th>','<th style="padding: 10px 20px;">')    
           ,'<td>','<td style="padding: 10px 20px;">')    
           ,'<thead><tr>','<tbody><tr style="background: #dfdfdf;color: #000000;">')    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Starts#',@TableStyle)    
   
     SET  @MarketingBody = REPLACE(@MarketingBody,'#Starts#', LTRIM(STR((Select Count(1) FROM #Starts ))))    
   DROP TABLE #Starts    
   END    
   ELSE    
   BEGIN    
     SET @MarketingBody = REPLACE(@MarketingBody, '#SQLResult_Starts#','No data found...')    
     SET @MarketingBody = REPLACE(@MarketingBody,'#Starts#', '0')    
   END    
   DECLARE @DtRange Varchar(50) = ''    
   IF CAST(@StartDate as date) = CAST(@EndDate as date)    
   BEGIN    
    SET @DtRange = CAST(CAST(@StartDate as date) as varchar(12))    
    SET @MarketingBody = REPLACE(@MarketingBody,'#DateTimeToday#', CAST(CAST(@StartDate as date) as varchar(12)))    
   END    
   ELSE    
   BEGIN    
    SET @DtRange = ' date range from ' + CAST(CAST(@StartDate as date) as varchar(12)) +' to ' + CAST(CAST(@EndDate as date) as varchar(12))    
    SET @MarketingBody = REPLACE(@MarketingBody,'#DateTimeToday#',' date range from ' + CAST(CAST(@StartDate as date) as varchar(12)) +' to ' + CAST(CAST(@EndDate as date) as varchar(12)))    
   END    
   
   SET @MarketingBody = REPLACE(@MarketingBody,'#sourceproslogo#', 'https://sourcepros.com/Content/images/logo.png')    
   
   --Select @SubjectLine, @MarketingBody    
   
   
   SET @SubjectLine = 'Daily Requirements, Hires, Offer Received, Submission, Interview, Not Hired and Terminate for '+ ISNULL(@DtRange,'')  
   DECLARE @ReturnID INT  = 0  
   EXEC [dbo].[Beta_usp_IU_EmailNotificationToUser]   
    --@EmailTo =  'SPReportsDailyReportTo@rangam.com',  
    @EmailTo = 'vaibhaviraval@rangam.com' ,  
    @EmailBCC = 'shaileshd@rangam.com;SPReportsTechTeam@rangam.com',  
    @EmailCC = null,  
    @EmailSubject   = @SubjectLine,  
    @EmailBody  = @MarketingBody,  
    @FromEmailID = 1,  
    @SenderUserID = 55,  
    @CompanyID  = 1,  
    @ID = @ReturnID   
   
   
  -- END      
  --END      
     
  SET NOCOUNT OFF      
 END TRY      
     
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

