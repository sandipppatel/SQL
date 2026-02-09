        
            
CREATE PROCEDURE [dbo].[Beta_usp_Report_DailyActionWise_V2]            
/*            
Author: Haresh Kyada            
Created On : 17-12-2019            
Parameters : Exec Beta_usp_Report_DailyActionWise   1,20,null,3,'01/01/2020','03/31/2020',1081,null,1,1081            
    Exec Beta_usp_Report_DailyActionWise_V2              
    1,20,null,0,'01/01/2021','03/31/2021',1081,null,1,1081            
            
DECLARE             
Updated : Country ID added by Nipul on 03/23/2023 - CAB # 8916            
----------------------------------------------------------------------------------------------------            
--Update History :-            
----------------------------------------------------------------------------------------------------            
--SrNo.     UpdatedDate         UpdatedBy                     Description            
--1.        10-(Aug)-2023		Kruti Tur                     Added source of candidate & requirement status in submission statistics report             
--2.        11-JAN-2024			Shailesh Desai                Added source of Candidate State and City in Export CAB ID - 10150            
--3.        04-Nov-2024			Ravisha Joshi                 Added sorting for ActionName column          
--4.        05-Nov-2024			Shailesh Desai                CAB ID - 10682        
--5.        13-Dec-2024			Shailesh Desai                Fix Hours issue when Hours is null set 0     
--6.		23-Jul-2025			Aravindhan					  Included Rejection Comment column    
--7.		8/8/2025			Srishti Gaur				  CABID 11048  
--8.		14 Aug 2025			Ravisha Joshi				  CABID 11938  
----------------------------------------------------------------------------------------------------            
*/            
@PageNo INT = 1            
,@PageSize INT = 20            
,@ClientIDs VARCHAR(2000)=NULL            
,@ActionID INT = 0            
,@StartDate DATETIME =   NULL ---'2017-06-05'            
,@EndDate DATETIME =  NULL ---'2017-06-10'            
,@UserID INT = 0            
,@SearchBy VARCHAR(100)='""'            
,@CompanyID TINYINT=0            
,@LogInUserID INT=0            
,@CountryID INT=0            
,@MspMasterID INT=0        
,@RequirementStatusID VARCHAR(MAX) = NULL  
,@SortColumn VARCHAR(250) = NULL,                              
@SortOrder NVARCHAR(10) = NULL,
@VMIDs VARCHAR(MAX) = NULL 
 AS            
BEGIN            
 BEGIN TRY            
            
  IF (@CountryID = 0)            
  BEGIN            
   SET @CountryID = NULL            
  END            
            
 IF @MspMasterID=0          
    BEGIN          
     SET @MspMasterID=NULL          
    END         
        
IF @RequirementStatusID IS NULL OR LTRIM(RTRIM(@RequirementStatusID)) = '0'  
BEGIN  
    SET @RequirementStatusID = NULL  
END  
  
DECLARE @IsRequirementStatusID INT = 0  
  
IF @RequirementStatusID IS NOT NULL AND LTRIM(RTRIM(@RequirementStatusID)) <> ''  
BEGIN  
    SET @IsRequirementStatusID = 1  
END    
   

IF OBJECT_ID('tempdb..#Users') IS NOT NULL
DROP TABLE #VMIDs;
 
CREATE TABLE #VMIDs (VMID INT);
 
IF (LTRIM(RTRIM(ISNULL(@VMIDs, ''))) <> '')
BEGIN
    INSERT INTO #VMIDs(VMID)
    SELECT DATA FROM [dbo].[Split](@VMIDs, ',');
END
	
  DECLARE @FilterBy INT=0            
   DECLARE @Inhouse INT =0            
    DECLARE @InHouseClientID INT=110            
              
    SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)             
     inner join UserPermission UM WITH(NOLOCK)            
      ON UM.PermissionID=P.PermissionID             
    WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID            
            
  IF (@SearchBy = '' OR @SearchBy IS NULL)            
   BEGIN             
    SET @SearchBy = '""';            
   END            
              
  declare @cnt int = 1, @firstRecord int, @varRole int  = 0            
  SET @firstRecord = (@pageNo - 1) * @pageSize              
              
  IF (@UserID IS NULL OR @UserID = '' OR @UserID = 0)            
   BEGIN            
    SET @UserID = 0;            
   END            
            
  DECLARE @IsClient INT=0            
  IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '')            
   BEGIN            
    SET @IsClient = 1;            
   END            
  --select @IsClient            
  IF (@StartDate IS NULL)            
   BEGIN            
    SET @StartDate = GETDATE();            
   END            
               
  IF (@EndDate IS NULL)            
   BEGIN            
    SET @EndDate = GETDATE();            
   END            
             
 --Default filter set as TR/TL.             
               
  SET @varRole = (SELECT roleid FROM UserMaster WHERE UserID = @UserID)            
  IF @varRole IN(8,14,13,35,36,28)            
   BEGIN            
    SET @FilterBy = 1            
   END            
  ELSE IF @varRole IN(2,33,34)            
   BEGIN            
    SET @FilterBy = 2            
   END            
  ELSE IF @varRole IN(11,12,30)            
   BEGIN            
    SET @FilterBy = 3            
   END            
              
              
            
              
 IF OBJECT_ID('tempdb..#TempSubmission') IS NOT NULL            
  BEGIN            
   DROP TABLE #TempSubmission             
  END            
  CREATE TABLE #TempSubmission (            
   RequirementID INT            
   ,CandidateID INT            
   ,MultipleSelectionID INT            
   ,SelectionID INT               
   )            
                   
                   
 IF @ActionID >= 8             
   BEGIN            
    INSERT INTO #TempSubmission            
    SELECT  S.RequirementID            
     ,S.CandidateID             
     ,MS.MultipleSelectionID            
     ,S.SelectionID            
    FROM Selection S WITH(NOLOCK)             
     INNER JOIN SingleSelection SS WITH(NOLOCK)            
      ON ss.SelectionID=S.SelectionID            
     INNER JOIN MultipleSelection MS WITH(NOLOCK)            
      ON S.SelectionID=Ms.SelectionID            
     WHERE S.CompanyID=@CompanyID            
      AND CAST( MS.ActionTakenDate AS DATE)  BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)              
      AND SS.ActionID >=  @ActionID and MS.ActionTaken = @ActionID            
   END             
  ELSE IF @ActionID IN (3,4,6)             
   BEGIN            
    INSERT INTO #TempSubmission            
    SELECT S.RequirementID            
     ,S.CandidateID             
     ,MS.MultipleSelectionID            
     ,S.SelectionID                 
    FROM Selection S WITH(NOLOCK)             
     INNER JOIN SingleSelection SS WITH(NOLOCK)            
      ON ss.SelectionID=S.SelectionID            
     INNER JOIN MultipleSelection MS WITH(NOLOCK)            
      ON S.SelectionID=Ms.SelectionID            
                 
     LEFT JOIN SubmissionTXN ST WITH(NOLOCK)            
      ON ST.MultipleSelectionID =Ms.MultipleSelectionID            
     LEFT JOIN  SubmissionMaster SbM WITH(NOLOCK)            
      ON Sbm.SubmissionID = ST.SubmissionID            
     LEFT JOIN SubmissionResume SR  WITH(NOLOCK)            
      ON SR.ResumeID=SbM.ResumeID            
     LEFT JOIN SubmissionByUser SU WITH(NOLOCK)            
      ON SU.submissionId=SbM.SubmissionID                  
     WHERE S.CompanyID=@CompanyID            
      AND CAST( MS.ActionTakenDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)            
      AND SS.ActionID >=  @ActionID and MS.ActionTaken = @ActionID            
      AND SS.ActionID NOT IN (8,9,10)            
      AND ((SS.ActionID = 3 and SbM.SubmissionStatus = 2)OR (SS.ActionID <> 3 and 1 = 1))            
   END            
  ELSE IF @ActionID = 5            
   BEGIN            
    INSERT INTO #TempSubmission            
    SELECT S.RequirementID            
     ,S.CandidateID             
     ,MS.MultipleSelectionID            
     ,S.SelectionID            
    FROM Selection S WITH(NOLOCK)             
     INNER JOIN SingleSelection SS WITH(NOLOCK)            
      ON ss.SelectionID=S.SelectionID            
     INNER JOIN MultipleSelection MS WITH(NOLOCK)            
      ON S.SelectionID=Ms.SelectionID            
     LEFT JOIN InterviewTXN IT WITH(NOLOCK)            
      ON IT.MultipleSelectionID = MS.MultipleSelectionID            
     LEFT JOIN InterviewMaster IM WITH(NOLOCK)            
      ON IM.InterviewID = IT.InterviewID            
     WHERE S.CompanyID=@CompanyID            
      AND CAST( IM.InterviewDateTime AS DATE)  BETWEEN  CAST(ISNULL(@StartDate, IM.InterviewDateTime) AS DATE) AND CAST(ISNULL(@EndDate, IM.InterviewDateTime) AS DATE)             
      AND SS.ActionID >=  5 AND MS.ActionTaken = 5            
      AND SS.ActionID NOT IN (8,9,10)            
                  
   END             
  ELSE IF @ActionID = 7             
   BEGIN            
    INSERT INTO #TempSubmission            
    SELECT S.RequirementID            
     ,S.CandidateID             
     ,MS.MultipleSelectionID            
     ,S.SelectionID                 
    FROM dbo.Selection AS S WITH(NOLOCK)          
     INNER JOIN dbo.SingleSelection SS  WITH(NOLOCK)            
      ON SS.SelectionID = S.SelectionID            
     INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK)            
      ON S.SelectionID = MS.SelectionID            
     INNER JOIN dbo.OfferAcceptedTxn OAT WITH(NOLOCK)            
      ON OAT.MultipleSelectionID = MS.MultipleSelectionID            
     INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK)            
      ON OAM.OfferAcceptedID = OAT.OfferAcceptedID            
     LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH(NOLOCK)            
      ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID            
     LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)            
      ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID                 
                 
    WHERE S.CompanyID=@CompanyID            
     AND SS.ActionID = 7            
     AND Ms.ActionTaken = 7            
     AND OAM.HiringStatusID = 2            
     AND CAST( OAM.CreatedDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE) AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)            
     AND EPSD.EmploymentProjectStatusMasterID  in (1,3,10,11)                          
   UNION             
   SELECT S.RequirementID            
    ,S.CandidateID             
    ,MS.MultipleSelectionID            
    ,S.SelectionID                
   FROM dbo.Selection S WITH(NOLOCK)            
    INNER JOIN dbo.SingleSelection SS  WITH(NOLOCK)            
     ON SS.SelectionID = S.SelectionID            
    INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK)            
     ON S.SelectionID = MS.SelectionID            
    INNER JOIN dbo.OfferAcceptedTxn OAT WITH(NOLOCK)            
     ON OAT.MultipleSelectionID = MS.MultipleSelectionID            
    INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK)            
     ON OAM.OfferAcceptedID = OAT.OfferAcceptedID            
    WHERE S.CompanyID=@CompanyID            
     AND SS.ActionID = 7            
     AND Ms.actionTaken = 7            
     AND OAM.HiringStatusID in (1,3)            
     AND CAST( OAM.CreatedDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)              
   END              
  ELSE IF (@ActionID = 0 OR @ActionID IS NULL)            
   BEGIN            
    INSERT INTO #TempSubmission            
    SELECT S.RequirementID            
     ,S.CandidateID             
     ,MS.MultipleSelectionID            
     ,S.SelectionID                 
    FROM Selection S WITH (NOLOCK)             
     INNER JOIN SingleSelection SS WITH (NOLOCK)            
      ON ss.SelectionID=S.SelectionID            
     INNER JOIN MultipleSelection MS WITH (NOLOCK)            
      ON S.SelectionID=Ms.SelectionID            
            
     LEFT JOIN SubmissionTXN ST  WITH(NOLOCK)            
      ON ST.MultipleSelectionID =MS.MultipleSelectionID            
     LEFT JOIN  SubmissionMaster SbM  WITH(NOLOCK)            
      ON Sbm.SubmissionID = ST.SubmissionID                         
WHERE S.CompanyID=@CompanyID            
      AND CAST(MS.ActionTakenDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)            
      AND SS.ActionID >= 3 and MS.ActionTaken = 3            
      AND SbM.SubmissionStatus = 2            
   END            
              
              
            
  SELECT SU.SubmissionID             
   ,Sel.SelectionID            
   --,CASE WHEN @ActionID = 3 THEN             
   -- DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate) ,ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate), RD.CreatedDate,'D')             
   --ELSE             
   -- DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate),SMUL.ActionTakenDate, RD.CreatedDate,'D')             
   --END As 'Days'            
   --,CASE WHEN @ActionID = 3 THEN            
   -- DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate),ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate), RD.CreatedDate,'H')             
   --ELSE            
   -- DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate),SMUL.ActionTakenDate, RD.CreatedDate,'H')             
   --END             
   ,ISNULL(CASE WHEN ISNULL(RD.ReOpenDate, RD.CreatedDate) < ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate) then             
        CASE  WHEN RD.ReOpenDate > ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate) THEN             
        DATEDIFF(HOUR, RD.CreatedDate, ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate))            
       ELSE             
        DATEDIFF(HOUR, ISNULL(RD.ReOpenDate, RD.CreatedDate), ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate))            
        END            
    WHEN ISNULL(RD.ReOpenDate, RD.CreatedDate) > ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate) THEN             
    DATEDIFF(HOUR, RD.CreatedDate, ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate))            
    END,0)        
               
   As 'Hours'            
   ,SM.BillRateFromClient            
   ,SM.PayRateToCandidate            
   ,SC.SubmissionComment            
   ,SR.ResumeID            
   ,AccountManagerComment=(SELECT STUFF((            
    SELECT ', ' + CONCAT(UM.DisplayUserName,' | Reviewed Date:',IDS.CommentDate, ', Comment: ',  IDS.IntensityComment)             
    FROM IntensityDetailSelection IDS WITH (NOLOCK)             
    INNER JOIN USERMASTER UM WITH(NOLOCK) ON  UM.Userid = IDS.UserID             
     WHERE S.SelectionID = IDS.SelectionID              
    AND UM.RoleID in(2,33,34) AND IDS.IntensityComment IS NOT NULL FOR XML PATH('')),1,1,'')            
      )            
            
   ,CM.ClientName            
   ,RM.RequirementCode            
   ,RequirementOpenDate =CONVERT(VARCHAR(12),RM.RequirementOpenDate ,101)              
   ,RAD.CityName            
   ,RAD.StateName            
   ,RAD.ZIPCode            
   ,RAD.BaseAddress            
   ,JTM.JobTitleText               
   ,CTM.CategoryName            
   ,CCT.ClientContactName               
   ,ReOpenDate=CONVERT(VARCHAR(12),RD.ReOpenDate,101)            
   ,CreatedDate=CONVERT(VARCHAR(12),rm.CreatedDate,101)               
   ,RM.RequirementID             
            
   ,CandidateName=ISNULL(NULLIF(CONCAT(CC.FirstName,' ',NULLIF(CONCAT(CC.LastName,' '),' ')),''),CC.EMAIL)            
   ,CC.CandidateID            
   ,UOwn.UserID            
   ,RecruiterName =Recruiter.DisplayUserName            
   ,AccountManagerName=ACname.DisplayUserName            
   ,ServiceDeliveryManager = SDMname.DisplayUserName            
   ,BDM = BDMUM.DisplayUserName            
   ,CurrentStatus=AM.ActionName            
   ,MS.ActionTakenDate            
   ,Owners=UOwn.DisplayUserName            
   ,COUNT(0) OVER() AS TotalCount             
   ,RM.JobTypeID as JobTypeID             
   ,S.ActionID              
   --,'' as FollowupUser            
   --,'' as EmailSentDate            
   ,FUM.DisplayUserName as FollowupUser            
   , format(SentDate,'MM/dd/yyyy hh:mm:tt') as EmailSentDate            
   ,COUNTRY.CountryName AS [Country]            
   ,GM.GenderText               
   ,HM.HumanRaceText            
   ,EM.EthnicityText            
   ,DM.DisabilityText            
   ,VSM.VeteranServeText            
   ,RequirementStatus = RSM.StatusName -- added by kruti            
   ,PNM.PortalNameText As SourceOfCandidate -- added by kruti            
   ,vwCand.CityName AS CandidateCity            
   ,vwCand.StateName AS CandidateState            
   ,CandidateEmail = CC.EMAIL      
   , (    
  SELECT TOP 1     
    CASE WHEN SS1.ActionID = 9 THEN RJM.RejectedComment ELSE NULL END    
  FROM RejectedMaster RJM WITH (NOLOCK)    
  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON RJM.MultipleSelectionID = MS1.MultipleSelectionID    
  INNER JOIN SingleSelection SS1 WITH (NOLOCK) ON MS1.SelectionID = SS1.SelectionID    
  WHERE SS1.SelectionID = Sel.SelectionID    
  ORDER BY RJM.RejectedID DESC    
) AS RejectedComment    
   ,CandidateCurrentStatus            
     = (Select top 1 CASE SS1.ActionID             
       WHEN 7            
        THEN (Select top 1 HSM1.HiringStatusText FROM dbo.OfferAcceptedTxn AS OA1 WITH (NOLOCK)             
          INNER JOIN dbo.OfferAcceptedMaster AS OAC1 WITH (NOLOCK) ON OA1.OfferAcceptedID = OAC1.OfferAcceptedID            
          INNER JOIN HiringStatusMaster HSM1 WIth (NOLOCK) on OAC1.HiringStatusID=HSM1.HiringStatusID            
         WHERE OA1.MultipleSelectionID = MS1.MultipleSelectionID             
         Order by OA1.OfferAcceptedID DESC            
         )            
       WHEN 6            
        THEN             
         (SELECT TOP 1 CASE WHEN OAM1.IsOfferReceived = 1 then 'Offer Recieved' ELSE 'Offer Declined' END            
         from dbo.OfferreceivedTxn AS OAT1 WITH (NOLOCK)             
          INNER JOIN dbo.OfferreceivedMaster AS OAM1 WITH (NOLOCK) ON OAM1.OfferReceivedID = OAT1.OfferReceivedID            
         Where  OAT1.MultipleSelectionID = MS1.MultipleSelectionID             
         ORDER BY OAM1.OfferReceivedID DESC            
         )            
       WHEN 5            
        THEN             
         (SELECT TOP 1 CASE WHEN IM1.InterviewResultID = 1 THEN 'Interview Pending'            
           WHEN IM1.InterviewResultID = 2 THEN 'Interview Not Attended'            
           WHEN IM1.InterviewResultID = 3 THEN 'Interview Completed'            
           WHEN IM1.InterviewResultID = 4 THEN 'Interview Rejected'            
           WHEN IM1.InterviewResultID = 5 THEN 'Interview Cancelled'            
           WHEN IM1.InterviewResultID = 6 THEN 'Interview Received'            
           WHEN IM1.InterviewResultID = 7 THEN 'Interview Accepted'            
           END            
           FROM InterviewTXN ITXN WITH (NOLOCK)             
            INNER JOIN InterviewMaster IM1 WITH (NOLOCK) ON ITXN.InterviewID = IM1.InterviewID            
           WHERE MS1.MultipleSelectionID = ITXN.MultipleSelectionID ORDER BY IM1.InterviewID DESC            
          )            
       WHEN 4            
        THEN             
         (SELECT TOP 1 CASE WHEN SM2.ShortlistedStatus = 0 or SM2.ShortlistedStatus is null THEN 'Shortlisted Pending'            
          WHEN SM2.ShortlistedStatus = 1 THEN 'Shortlisted Rejected'            
          WHEN SM2.ShortlistedStatus = 2 THEN 'Shortlisted Interview Received'            
          WHEN SM2.ShortlistedStatus = 3 THEN 'Shortlisted Declined'            
          END FROM ShortlistedMaster SM2 WITH (NOLOCK) WHERE SM2.MultipleSelectionID =  MS1.MultipleSelectionID            
          Order by SM2.ShortlistedID DESC            
          )            
       ELSE Am1.ActionName             
       END             
      FROM SingleSelection SS1 WITH(NOLOCK)              
        INNER JOIN MultipleSelection MS1 WITH(NOLOCK) ON SS1.SelectionID = MS1.SelectionID            
        INNER JOIN ACtionMaster Am1 WIth (NOLOCK) on AM1.ActionID=SS1.ActionID            
      WHERE Sel.SelectionID = Ss1.SelectionID ORDER BY 1 desc            
     )            
  FROM #TempSubmission TS             
    INNER JOIN Selection Sel WITH(NOLOCK)            
     ON Sel.SelectionID = TS.SelectionID            
    INNER JOIN SingleSelection S WITH(NOLOCK)            
     ON S.SelectionID = TS.SelectionID            
    INNER JOIN MultipleSelection MS WITH(NOLOCK)            
     --ON  MS.MultipleSelectionID = TS.MultipleSelectionID         -- comment and add below condition for 11938
	 ON MS.ActionTaken = S.ActionID AND MS.SelectionID = S.SelectionID
    LEFT JOIN UserMaster UOwn WITH(NOLOCK)            
     ON UOwn.UserID=MS.UserID            
            
    INNER JOIN CandidateMaster CC WITH(NOLOCK)            
     ON CC.CandidateID=TS.CandidateID            
                
    INNER JOIN ActionMaster AM WITH(NOLOCK)            
     ON AM.ActionID = S.ActionID            
                
    INNER JOIN RequirementMaster RM WITH(NOLOCK)            
     ON RM.RequirementID=TS.RequirementID            
    LEFT JOIN CategoryMaster CTM WITH(NOLOCK)            
     ON RM.CategoryID = CTM.CategoryID            
    LEFT JOIN JobTitleMaster JTM WITH(NOLOCK)            
     ON JTM.JobTitleID=RM.JobTitleID            
    LEFT JOIN ClientMaster CM WITH(NOLOCK)            
     ON CM.ClientID=RM.ClientID            
    LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)            
     ON RUT.RequirementID=RM.RequirementID            
    LEFT JOIN UserMaster ACname WITH(NOLOCK)            
     ON ACname.UserID=RUT.AccountManager            
    LEFT JOIN UserMaster SDMname WITH(NOLOCK)            
     ON SDMname.UserID=RUT.SDMID            
    LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK)            
      ON RBDM.RequirementID = RM.RequirementID            
    LEFT JOIN UserMaster BDMUM WITH(NOLOCK)            
      ON BDMUM.UserID = RBDM.BDMUserID            
    LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)            
     ON RVM.RequirementID=RM.RequirementID            
    LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)            
     ON CCT.ClientContactTxnID=RVM.ClientContactTxnID            
    LEFT JOIN RequirementLocation RL WITH(NOLOCK)            
     ON RL.RequirementID=RM.RequirementID            
    LEFT JOIN Beta_vw_AddressDetail RAD WITH(NOLOCK)            
     ON RAD.AddressID=RL.AddressID            
    LEFT JOIN RequirementDates RD WITH(NOLOCK)            
     ON RD.RequirementID=RM.RequirementID                  
    LEFT JOIN MultipleSelection SMUL WITH(NOLOCK)            
     ON SMUL.SelectionID =TS.SelectionID AND SMUL.ActionTaken=3            
    LEFT JOIN SubmissionTXN ST WITH(NOLOCK)            
     ON ST.MultipleSelectionID =SMUL.MultipleSelectionID            
    LEFT JOIN  SubmissionMaster SM WITH(NOLOCK)            
     ON SM.SubmissionID = ST.SubmissionID            
    LEFT JOIN  SubmissionComment SC WITH(NOLOCK)            
     ON SC.SubmissionID = ST.SubmissionID            
    LEFT JOIN SubmissionResume SR  WITH(NOLOCK)            
     ON SR.ResumeID=SM.ResumeID            
    LEFT JOIN SubmissionByUser SU WITH(NOLOCK)            
     ON SU.submissionId=SM.SubmissionID             
    LEFT JOIN UserMaster Recruiter WITH(NOLOCK)            
     ON Recruiter.UserID=SU.UserId                
    LEFT JOIN (            
     SELECT ROW_NUMBER() OVER( ORDER BY EmailNotificationToUserID DESC )RowNum            
      ,efo.RequirementID            
    ,efo.CandidateID            
      ,SentDate            
      ,SenderUserID            
     FROM EmailNotificationToUser efo WITH(NOLOCK)             
      INNER JOIN #TempSubmission TR ON TR.RequirementID=efo.RequirementID AND TR.CandidateID=efo.CandidateID            
     WHERE efo.RequirementID > 0            
    ) sFollow ON sFollow.RequirementID=Sel.RequirementID             
     AND sFollow.CandidateID=Sel.CandidateID             
     AND sFollow.RowNum=1            
    LEFT JOIN UserMaster FUM WITH(NOLOCK)            
     ON FUM.UserID=sFollow.SenderUserID            
    INNER JOIN CountryMaster COUNTRY WITH(NOLOCK)            
     ON COUNTRY.CountryID = RM.CountryID            
    --Added By Shailesh Desai On 31 May 2023            
    LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = Sel.CandidateID            
    LEFT JOIN GenderMaster GM WITH(NOLOCK) ON GM.GenderID = CGT.GenderID            
    LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = Sel.CandidateID            
    LEFT JOIN EthnicityMaster EM WITH(NOLOCK) ON EM.EthnicityID = CET.EthnicityID            
    LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = Sel.CandidateID            
    LEFT JOIN HumanRaceMaster HM WITH(NOLOCK) ON HM.HumanRaceID = CRT.HumanRaceID            
    LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = Sel.CandidateID            
    LEFT JOIN DisabilityMaster DM WITH(NOLOCK) ON DM.DisabilityID = CDT.DisabilityID            
    LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = Sel.CandidateID            
    LEFT JOIN VeteranServeMaster VSM WITH(NOLOCK) ON VSM.VeteranServeID = CVT.VeteranServeID            
    LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID -- added by kruti            
    LEFT JOIN StatusMaster RSM WITH(NOLOCK) ON RSM.StatusID = RST.StatusID -- added by kruti            
    -- LEFT JOIN CandidateRegistrationSourceMaster ARSM WITH (NOLOCK) ON ARSM.CandidateRegistrationSourceMasterId = CC.CandidateRegistrationSourceMasterId -- added by kruti            
    LEFT JOIN CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CC.CandidateID -- added by kruti            
    LEFT JOIN PortalNameMaster PNM WITH(NOLOCK) ON PNM.PortalNameID = CP.PortalNameID -- added by kruti            
    LEFT JOIN View_Candidate_Address vwCand WITH(NOLOCK) ON vwCand.CandidateID = CC.CandidateID     
 --LEFT JOIN RejectedMaster RJM WITH(NOLOCK) ON RJM.MultipleSelectionID = MS.MultipleSelectionID    
       
          
    Where             
     ((@Inhouse>0 AND 1=1)            
        OR( @Inhouse=0 AND             
        (RM.ClientID<>@InHouseClientID            
        OR (RM.RequirementID IN (            
        (select a.RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)            
          union select a.RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID            
          union select a.RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)            
        ))))            
    AND ((@FilterBy = 1 AND ((@UserID = 0 and 1 = 1) OR (@UserID <> 0 and UOwn.UserID = @UserID )))            
      OR (@FilterBy = 2 AND ((@UserID = 0 AND 1 = 1) OR (@UserID <> 0 AND RUT.AccountManager = @UserID)))            
      OR (@FilterBy = 3 AND ((@UserID = 0 AND 1 = 1) OR (@UserID <> 0 AND RUT.SDMID = @UserID)))            
      OR (@FilterBy=0 AND 1=1)            
       )            
     AND ((@IsClient=0 AND 1 = 1)             
      OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))            
     AND (( @SearchBy <> '""'             
      AND (CONTAINS((CC.FirstName,            
        CC.LastName,            
        CC.Email,            
        CC.Home,            
        CC.Work,            
        CC.Mobile            
        ),@SearchBy)            
      OR EXISTS (Select 1 from CandidateResume CR WITH (NOLOCK)             
         LEFT JOIN ResumeSkills RS WITH(NOLOCK)             
          ON RS.ResumeID = CR.ResumeID            
         LEFT JOIN SkillDetail SD WITH(NOLOCK)            
          ON SD.SkillsID = RS.SkillsID            
         LEFT JOIN SkillMaster SM WITH(NOLOCK)            
          ON  SM.SkillID = SD.SkillID            
         WHERE CONTAINS(SkillName, @SearchBy)            
         AND CR.CandidateID = CC.CandidateID)            
        OR CONTAINS((RM.RequirementCode),@SearchBy)            
        OR CONTAINS((JTM.JobTitleText),@SearchBy)            
        --OR CONTAINS((RAD.ZIPCode),@SearchBy)            
        --OR CONTAINS((RAD.CityName),@SearchBy)            
        --OR CONTAINS((RAD.StateName),@SearchBy)            
        )            
        )            
        OR (@SearchBy = '""'OR @SearchBy IS NULL AND 1=1)            
      )            
     AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)       
  AND RM.CompanyID=@CompanyID      
  AND CM.MSPMasterID=ISNULL(@MSPMasterID,CM.MSPMasterID)  
  AND (NOT EXISTS (SELECT 1 FROM #VMIDs) OR CCT.ClientContactTxnID in ( Select VMID from #VMIDs) ) 
  AND ((@IsRequirementStatusID=0 AND 1 = 1)   
  OR (@IsRequirementStatusID = 1 AND RSM.StatusID IN (SELECT TRY_CAST(data AS INT) 
      FROM dbo.Split(@RequirementStatusID, ',')  
      WHERE TRY_CAST(data AS INT) IS NOT NULL))) 
    Order by TS.RequirementID,             
    CASE WHEN @SortColumn = 'CurrentStatus' AND @SortOrder ='ASC' THEN ActionName END ASC,                              
    CASE WHEN @SortColumn = 'CurrentStatus'  AND @SortOrder ='DESC' THEN ActionName END DESC            
    OFFSET @firstRecord Rows            
    Fetch NEXT @PageSize Rows Only Option (recompile);            
  SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

