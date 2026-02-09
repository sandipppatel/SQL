	  
CREATE   PROCEDURE [dbo].[Beta_usp_RequirementMatches_Assessment]    
--Author  : Haresh Kyada    
--Created On : 11/20/2018    
--Description : RequirementMatches Assessment details...............    
--Parameters : exec Beta_usp_RequirementMatches_Assessment @PageNo = 1,@PageSize = 150,@ActionID  =1,@CandidateID=152512,@ClientAccountTypeID  =1,@companyID=1    
    
--SrNo. UpdatedDate           UpdatedBy            Description    
--1. 22-FEB-2024        Shailesh Desai    CAB ID 10229 Added CallConfirmed in Select    
  --2.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons  
  --3. 23-Sept-2025 Abhishek Thakur   Added Source property  
  --4.  30-sept-2025    Haresh Kyada       Remove the LinkID IS NULL condition, as the logic is now based on CandidateID. If a RangamWorks CandidateID is provided, the jobs should be displayed accordingly..  
@PageNo INT = 1    
,@PageSize INT = 20    
,@ActionID INT =1    
,@CandidateID INT =NULL    
,@ClientAccountTypeID INT =1    
,@CompanyID TINYINT=0    
,@userID INT=0    
AS    
BEGIN    
 BEGIN TRY    
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON    
  DECLARE @OLat float    
    ,@OLong float    
  DECLARE @DegToRad float = 57.29577951    
  DECLARE @firstRecord INT    
    
  SET @firstRecord = (@pageNo - 1) * @pageSize    
  DECLARE @Inhouse INT =0    
  DECLARE @InHouseClientID INT=110    
      
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)     
    inner join UserPermission UM WITH(NOLOCK)    
     ON UM.PermissionID=P.PermissionID     
    WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID    
    
  Select @OLat=zm.Latitude    
    ,@OLong=zm.Longitude     
    from CandidateMaster cm    
    inner join CandidateContactTxn cct WITH (NOLOCK) ON cm.CandidateID=cct.CandidateID    
    inner join AddressMaster am WITH (NOLOCK) ON am.AddressID=cct.AddressID    
    inner join ZIPCodeMaster zm WITH (NOLOCK) ON am.ZIPCodeID=zm.ZIPCodeID    
    WHERE CM.CandidateID=@CandidateID AND cm.CompanyID=@CompanyID    
    
      
  --Delete Temp if Exists    
  IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL    
   BEGIN    
    DROP TABLE #tmpZip    
   END    
  CREATE TABLE #tmpZip (ZIPCodeID INT,Latitude DECIMAL,Longitude DECIMAL,Miles DECIMAL)    
       
   DECLARE @GEO1 GEOGRAPHY=NULL    
   --==================================================    
   IF @OLat IS NOT NULL AND @OLong IS NOT NULL    
    BEGIN    
     SET @geo1= GEOGRAPHY::Point(@OLat, @OLong, 4326)    
     --INSERT INTO #tmpZip(ZIPCodeID,Latitude,Longitude,Miles)    
     --SELECT ZIPCodeID    
     --,Latitude    
     --,Longitude    
     --,ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) AS Miles      
     --FROM     
     --ZIPCodeMaster  WITH(NOLOCK)     
     --WHERE CompanyID=@CompanyID    
    END    
   --ELSE    
   -- BEGIN    
   --  INSERT INTO #tmpZip(ZIPCodeID,Latitude,Longitude,Miles)    
   --  SELECT ZIPCodeID    
   --  ,Latitude    
   --  ,Longitude    
   --  ,0 AS Miles      
   --  FROM     
   --  ZIPCodeMaster  WITH(NOLOCK)     
   --  WHERE CompanyID=@CompanyID    
   -- END    
   --========================================================================    
    
  SELECT    
   S.SelectionID     
   ,S.CandidateID    
   ,RM.RequirementID    
   ,RM.RequirementCode    
   ,ms.ActionTakenDate    
   ,ClientContactName=ISNULL(CCT.ClientContactName,'--')    
   ,CLM.ClientName  
   -- Added Property   
   ,CSM.SourceText  
   ,SubmittedBy=UM.DisplayUserName     
   ,RequirmentLoc=CONCAT( AM.Latitude, ',',AM.Longitude)    
   ,CandidateLoc=CONCAT( @OLat,',',@OLong )           
   ,PayRateToCandidate =NULLIF(CONVERT(VARCHAR,RR.PayRateToCandidate) + '/'+ PT.PayRateTypeText,'')           
   ,BillRateFromClient =NULLIF(CONVERT(VARCHAR,RR.BillRateFromClient) + '/'+ PT.PayRateTypeText,'')    
   ,CLM.ClientAccountTypeID       
   ,CandidateFlagStatus=CF.candidateID    
   ,IsHired=case when Hired.CandidateID>0 then 1 else 0 end    
   ,flags.UnSubscribedSMS    
   --,zm.Miles    
   ,CASE WHEN @GEO1 IS NOT NULL AND AM.Latitude IS NOT NULL THEN  ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(AM.Latitude,0),ISNULL(AM.Longitude,0), 4326)))/ 1609.344, 2) ELSE 0 END  AS Miles     
   ,COUNT(S.SelectionID) OVER () TotalCount    
   ,JT.JobTypeID    
   ,(SELECT MAX(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK)     
    LEFT JOIN CallConversation cc WITH (NOLOCK)     
     ON cc.CallConversationID=cct.CallConversationID        
    WHERE cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID         
    )      
   as CallConfirmed    
  FROM Selection S WITH (NOLOCK)    
   INNER JOIN SingleSelection SS WITH (NOLOCK)     
    ON ss.SelectionID = S.SelectionID    
   INNER JOIN MultipleSelection MS WITH (NOLOCK)     
    ON S.SelectionID = Ms.SelectionID    
   LEFT JOIN RequirementMaster RM WITH (NOLOCK)     
    ON S.RequirementID = RM.RequirementID    
   LEFT JOIN RequirementRate RR WITH (NOLOCK)     
    ON RR.RequirementID = RM.RequirementID    
   LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK)     
    ON PT.PayRateTypeID= RR.PayRateTypeID    
   LEFT JOIN RequirementLocation RL WITH (NOLOCK)     
    ON RL.RequirementID = RM.RequirementID    
   LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK)     
    ON am.AddressID=RL.AddressID       
   LEFT JOIN UserMaster UM WITH (NOLOCK)     
    ON um.UserID = Ms.UserID    
   LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK)     
    ON RVM.RequirementID= RM.RequirementID    
   LEFT JOIN ClientContactTxn CCT WITH (NOLOCK)     
    ON CCT.ClientContactTxnID= RVM.ClientContactTxnID      
   LEFT JOIN ClientMaster CLM WITH (NOLOCK)     
    ON CLM.ClientID= RM.ClientID    
   LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)     
    ON CF.CandidateID = s.CandidateID    
   LEFT JOIN Beta_vw_HiredCandidateList Hired WITH(NOLOCK)     
    ON Hired.CandidateID = s.CandidateID    
   LEFT JOIN Beta_vw_Candidate_Flags flags WITH(NOLOCK)     
    ON flags.CandidateID = s.CandidateID    
    LEFT JOIN JobTypeMaster JT WITH(NOLOCK)    
    ON RM.JobTypeID=JT.JobTypeID   
 --- Added joins to get the source of the candidate  
 LEFT JOIN CandidateMaster CM WITH (NOLOCK)  
  ON CM.CandidateID = S.CandidateID AND CM.CompanyID = S.CompanyID  
  LEFT JOIN CandidateSourceMaster CSM WITH (NOLOCK)  
  ON CM.CandidateSourceMasterID = CSM.CandidateSourceMasterID  
  WHERE SS.ActionID =@ActionID     
   AND MS.ActionTaken=@ActionID     
   AND S.CandidateID=@CandidateID     
   AND S.CompanyID=@CompanyID     
   AND ((@Inhouse>0 AND 1=1)    
   OR( @Inhouse=0 AND     
   (RM.ClientID<>@InHouseClientID    
   OR (RM.RequirementID IN (    
   (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)    
     union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID    
     union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)    
   ))))    
     
      
  ORDER BY MS.ActionTakenDate DESC Offset @firstRecord ROWS    
    
  FETCH NEXT @pageSize rows ONLY;    
    
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

