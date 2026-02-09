            
CREATE PROCEDURE[dbo].[USP_SC_Hired_Tab_Consultants]            
--========================================================            
-- Author  : Haresh Kyada             
-- Created date: 02/13/2019            
-- Description : Get ALL HIRED TAb Consulatnats list...            
--=============================================            
--  Consulatnst Status :             
--    ALL =1            
--    Pending Paperwork=2            
--    Past Contract Completed=3            
--    Past Contract Active=4             
-- Other Status :             
--    Only Terminated=1             
--    Include Terminated=2            
--    Only 401K Enrolled=3            
--=============================================            
--  Parameters :             
/* Exec [Beta_usp_Hired_Tab_Consultants]             
       @PageNo =1,            
      @PageSize =500,            
      @ClientID =0,             
      @ContractTypeID =0,            
      @CandidateID =0,            
      @RequirementID =0,            
      @StartDate =NULL,--'2015-01-01 00:00:00',            
      @EndDate =NULL,--'2015-12-31 00:00:00',            
      @EmployeesStatus =2,            
      @FilterID =0,            
      @OnBoardExecutiveID=0,            
      @InHouse=0,            
      @InHouseStatusID=0,            
      @OrderBy = 'sDate',            
      @SortBy = 0, --Asc=0 ,desc=1            
      @CompanyID =1                  
                  
*/            
            
--Updated by Sweta rana : 4-2-2020            
-- Added IsRemote to Select for COVID-19 Changes            
-- Updated By Shailesh Desai ON 02 JAN 2023            
 -- Added Condition For Redeployment List            
 --Updated By : Shailesh Desai On 09 Jan 2023            
 -- Added Condition for Removing Duplicate Record of Redeployment List                 
 --1.  Brijesh    23-Apr-2025    Added companyid in selection and singleselection join    
  
 --Change History                   
--SR.No     Name             Date                 Changes            Reason                  
--1.  Brijesh    23-Apr-2025    Added companyid in selection and singleselection join    
--2   Shailesh Desai   31-July-2025         Adding -- When OnBoardingExecutive Not on record  
  
--========================================================            
 --Declare            
@PageNo INT = 1            
,@PageSize INT=20            
,@ClientID INT = 0   -----------  RCI = 110 , Amway = 161, SANOFI = 115            
,@ContractTypeID INT =0            
,@CandidateID INT =0            
,@RequirementID INT =0            
,@StartDate VARCHAR(20)=NULL            
,@EndDate VARCHAR(20)=NULL            
,@EmployeesStatus INT=0 --ALL =1,Pending Paperwork=2,Past Contract Completed=3,Past Contract Active=4             
,@FilterID INT=0 -- ,Only Terminated=1 ,Include Terminated=2,Only 401K Enrolled=3            
,@OnBoardExecutiveID INT=0 -- onboarding team userid            
,@InHouse BIT = 0  -- 1 = Filter Consultant For RCI Client , 0 Exept RCI Client Consultant            
,@InHouseStatusID INT = 0 --RCI (2 - Hired Consultant , 3 - Not Hired Consultant , 4 - Concluded Consultant)            
,@IsPendingDocuments BIT=0            
,@OrderBy VARCHAR(50) = 'sDate'            
,@SortBy BIT = 0 --Asc=0 ,desc=1            
,@CompanyID TINYINT =0            
,@StateID INT=0            
,@IsRedeployment BIT=0            
,@IsExtension BIT=0
,@UserID INT=0
AS                   
BEGIN                      
 BEGIN TRY            
 SET NOCOUNT ON;             
              
          DECLARE @PermissionID INT;        
        
 SELECT @PermissionID = PermissionID        
 FROM UserPermission WITH (NOLOCK)        
 WHERE UserID = @UserID        
   AND PermissionID = (        
   SELECT KeyValue        
   FROM AppConfig WITH (NOLOCK)        
   WHERE KeyText = 'RangamWorks-Groups'        
   );        
        SET @PermissionID = ISNULL(@PermissionID, 0);  
		
 DECLARE @cnt INT = 0, @firstRecord INT             
 SET @firstRecord = (@pageNo - 1) * @pageSize              
            
 IF @ClientID IS NULL            
  BEGIN            
   SET @ClientID=0            
  END            
 IF @StateID IS NULL            
  BEGIN            
   SET @StateID=0            
  END            
 IF OBJECT_ID('tempdb..#Temp_Employees') IS NOT NULL            
  BEGIN            
   DROP TABLE #Temp_Employees            
  END            
            
 IF OBJECT_ID('tempdb..#TempSelectionID') IS NOT NULL            
  BEGIN            
   DROP TABLE #TempSelectionID             
  END            
 IF OBJECT_ID('tempdb..#Cand') IS NOT NULL            
  BEGIN            
   DROP TABLE #Cand            
  END            
 IF @OnBoardExecutiveID IS NULL            
  BEGIN            
   SET @OnBoardExecutiveID=0            
  END            
  IF(@EmployeesStatus=5)-- @EmployeesStatus 5 -- is for active head count in betweeb date range             
   BEGIN            
    SET @InHouse=0         
   END            
 CREATE TABLE #TempSelectionID (SelectionID INT,cnt INT )            
 CREATE TABLE #Temp_Employees (SelectionID INT,CandidateID INT ,RequirementID INT ,ClientID INT ,ContractTypeID INT,            
     EmploymentStartDate DATETIME,EmploymentEndDate DATETIME,            
     EmploymentProjectStatusMasterID INT,HiringStatusID INT,TotalPendingDocument INT)            
            
 INSERT INTO #Temp_Employees(SelectionID,CandidateID,RequirementID,ClientID,ContractTypeID,EmploymentStartDate,EmploymentEndDate,            
      EmploymentProjectStatusMasterID,HiringStatusID,TotalPendingDocument)            
  SELECT  DISTINCT S.SelectionID,            
   CM.CandidateID,            
   RM.RequirementID,            
   CL.ClientID,            
   OAM.ContractTypeID,            
   EmploymentStartDate=ISNULL(e.EmploymentStartDate,OAM.OfferAcceptedStartDate),--if not saved in emplyment            
   EmploymentEndDate=ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate)              
   ,EPSD.EmploymentProjectStatusMasterID            
   ,HSM.HiringStatusID             
   ,PendingDocumentsCnt=(SELECT  COUNT(0)            
      FROM vw_ConsultantPendingDocument  vcd             
      WHERE vcd.ContractTypeID=OAM.ContractTypeID            
      AND vcd.ClientID=CL.ClientID            
      AND vcd.ClientDocumentOnContractID NOT IN            
      (SELECT ISNULL(ClientDocumentOnContractID,0)             
      FROM ClientHiringDocument CHM WITH(NOLOCK)            
       WHERE chm.EmploymentOATXNID=E.EmploymentOATXNID            
     ))            
                 
  FROM Selection S WITH(NOLOCK)            
   INNER JOIN SingleSelection SS WITH(NOLOCK)            
    ON S.SelectionID=SS.SelectionID            
   INNER JOIN CandidateMaster CM WITH(NOLOCK)                 
    ON CM.CandidateID=S.CandidateID            
   INNER JOIN RequirementMaster RM WITH(NOLOCK)                 
    ON S.RequirementID=RM.RequirementID            
   INNER JOIN ClientMaster CL WITH(NOLOCK)                   
    ON RM.ClientID=CL.ClientID            
   INNER JOIN MultipleSelection MS WITH(NOLOCK)                 
    ON MS.SelectionID=S.SelectionID            
   INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)                 
    ON OAT.MultipleSelectionID=MS.MultipleSelectionID            
   INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)                 
    ON OAM.OfferAcceptedID=OAT.OfferAcceptedID            
   LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)                 
    ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID            
   INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)                 
    ON HSM.HiringStatusID=OAM.HiringStatusID            
   LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)                 
    ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID            
   LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)                 
    ON CCTX.CandidateID=CM.CandidateID --Change made by Nehal            
   LEFT OUTER JOIN Employment E WITH(NOLOCK)                 
    ON EOTxn.EmploymentOATXNID=E.EmploymentOATXNID            
   LEFT OUTER JOIN (            
    SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate            
    FROM EmploymentEnd ED WITH(NOLOCK)             
    WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)            
      WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID             
      GROUP BY ED1.EmploymentOATXNID)     
    ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID             
   LEFT JOIN OnBoardingExecutiveTxn OnBroadExe WITH(NOLOCK)            
    ON OnBroadExe.OfferAcceptedID=OAM.OfferAcceptedID            
   WHERE S.CompanyID=@CompanyID            
    AND SS.ActionID=7 AND MS.ActionTaken=7             
                
    AND ((@InHouse =1 AND CL.ClientID = 110 ) OR            
     (((@Inhouse=0 AND @ClientID <> 0 AND @ClientID <> 110 )AND CL.ClientID = @ClientID )             
     OR            
      ((@Inhouse=0 AND @ClientID <> 0 AND @ClientID = 110 )AND CL.ClientID = @ClientID AND (OAM.OfferAcceptedEndDate >= GETDATE() OR OAM.OfferAcceptedEndDate IS NULL ))             
     OR            
    ((@Inhouse=0 AND @ClientID = 0)AND CL.ClientID <> 110 AND 1=1)))            
     --conditio for 401 Enrolled            
    AND ( (@FilterID <> 3 AND 1=1)            
      OR (@FilterID =3 AND EXISTS (SELECT 1 FROM CandidateFlag CF WITH(NOLOCK)             
     WHERE cf.FlagID=6 AND cf.CandidateID = s.CandidateID ))            
      )            
    AND  ((@OnBoardExecutiveID <> 0 AND  OnBroadExe.UserID= @OnBoardExecutiveID)            
     OR(@OnBoardExecutiveID = 0  AND 1 = 1))            
     
	 AND (        
        (@PermissionID = 0 AND NOT EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = CM.CandidateID        
              AND cr.CompanyID = CM.CompanyID        
        ))        
	  OR        
			(@PermissionID > 0 AND EXISTS (        
				SELECT 1         
				FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
				WHERE cr.CandidateID = CM.CandidateID        
				  AND cr.CompanyID = CM.CompanyID        
			))        
	  )

 CREATE NONCLUSTERED INDEX ix_SelectionId on #Temp_Employees(SelectionID)             
             
 IF(@IsRedeployment > 0)            
  BEGIN            
            
   SELECT c.CandidateId             
   INTO #Cand             
   FROM  #Temp_Employees  c                                
   WHERE c.CandidateID in (SELECT CandidateId FROM [dbo].[VW_Hired] GROUP BY CandidateID HAVING Count(1)> 1)            
   AND (@StartDate IS NOT NULL AND CAST(c.EmploymentStartDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)            
   OR (@StartDate IS NULL AND 1=1)            
   )            
               
   set @cnt = @cnt + 1            
   Insert into #TempSelectionID            
   Select SelectionID,@cnt             
 from #Temp_Employees tt            
   WHERE tt.CandidateID in (SELECT CandidateId FROM [dbo].[VW_Hired] GROUP BY CandidateID HAVING Count(1)> 1)            
   AND (@StartDate IS NOT NULL AND CAST(tt.EmploymentStartDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)            
   OR (@StartDate IS NULL AND 1=1))            
   --Where tt.CandidateId  in (Select CandidateId from #Cand)            
                     
  END            
 ELSE IF @IsExtension > 0             
  BEGIN            
                 
   set @cnt = @cnt + 1            
            
      Insert into #TempSelectionID            
     SELECT Ms.SelectionID ,@cnt  from Employment  E WITH(NOLOCK)             
      INNER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID                 
      INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID                
      INNER JOIN MultipleSelection MS WITH(NOLOCK) ON OAT.MultipleSelectionID=MS.MultipleSelectionID                 
     Where E.IsExtensionReceived = 1             
       AND CAST(E.ExtensionReceivedOn as date)  BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as Date)            
                  
  END            
 ELSE            
  BEGIN            
   IF(@EmployeesStatus=5)-- @EmployeesStatus 5 -- is for active head count in betweeb date range             
    BEGIN            
   SET @InHouse=0            
   IF(@StartDate IS NULL)            
    BEGIN            
     SET @StartDate=GETDATE()            
    END            
   IF(@EndDate IS NULL)            
    BEGIN            
     SET @EndDate=GETDATE()            
    END            
   SET @cnt = @cnt + 1            
            
   INSERT INTO #TempSelectionID            
   SELECT SelectionID,@cnt FROM #Temp_Employees             
   WHERE  ((CONVERT(VARCHAR(6),EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)            
      AND CONVERT(VARCHAR(6),EmploymentEndDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12))            
      OR (CONVERT(VARCHAR(6),EmploymentStartDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)            
      AND CONVERT(VARCHAR(6),EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)            
      ))            
      AND ((CONVERT(VARCHAR(6),EmploymentEndDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12))             
      AND EmploymentProjectStatusMasterID  not in (3))            
      AND ClientID <> 110               
                 
      AND (HiringStatusID = 2              
      AND EmploymentProjectStatusMasterID IN (1,10,11) )                        
   END            
             
             
   IF(@EmployeesStatus IS NOT NULL AND @EmployeesStatus > 1)            
     BEGIN            
   IF (@EmployeesStatus = 2)            
    BEGIN            
     IF(@FilterID=3 OR @FilterID=0)AND @InHouse=0 --only enrolled for 401K and 0 FOR ALL            
      BEGIN            
       SET @cnt = @cnt + 1            
       INSERT INTO #TempSelectionID            
       SELECT SelectionID,@cnt FROM #Temp_Employees             
       WHERE HiringStatusID = 2              
        AND EmploymentProjectStatusMasterID IN (1,10,11) --1 -current,--10 Serving Notice Period,--11 Waiting for information              
      END             
    END            
   ELSE IF (@EmployeesStatus = 3)            
    BEGIN            
     SET @cnt = @cnt + 1            
   INSERT INTO #TempSelectionID            
     SELECT SelectionID,@cnt FROM #Temp_Employees             
     WHERE (CONVERT(DATETIME,EmploymentEndDate) < GETDATE()             
      AND EmploymentProjectStatusMasterID = 3)            
    END            
   ELSE IF (@EmployeesStatus = 4)            
    BEGIN            
     SET @cnt = @cnt + 1            
     INSERT INTO #TempSelectionID            
     SELECT SelectionID,@cnt FROM #Temp_Employees             
     WHERE (CONVERT(DATETIME,EmploymentEndDate) <  GETDATE()              
      AND HiringStatusID=2             
      AND EmploymentProjectStatusMasterID IN (1,10,11))            
    END            
  END            
   ELSE             
     BEGIN            
   IF (@FilterID=3 OR @FilterID=0)AND @InHouse=0             
    BEGIN            
     SET @cnt = @cnt + 1            
      INSERT INTO #TempSelectionID            
      SELECT SelectionID,@cnt FROM #Temp_Employees             
      WHERE EmploymentProjectStatusMasterID not in (4,5,7,8) ------------Add by Sandip patel on 15/07/2016            
       AND HiringStatusID = 2 ------------Comment by Sandip patel on 15072016 for remove Statusid  = 3 (Not Hired)            
    END               
  END             
               
            
   IF(@FilterID = 1 AND @InHouse=0 )--ONLY TERMINATED            
     BEGIN            
   SET @cnt = @cnt + 1            
   INSERT INTO #TempSelectionID            
   SELECT SelectionID,@cnt FROM #Temp_Employees             
   WHERE HiringStatusID = 2             
    AND EmploymentProjectStatusMasterID in (4,5,7,8) -----------  EmploymentProjectStatusMasterID = 8 (means 8 = Terminated)            
  END            
   ELSE            
    BEGIN            
     IF @FilterID= 2 AND @InHouse=0  --INCLUDE TERMINATED            
      BEGIN             
       IF (@EmployeesStatus <= 1) --- ALL Stage            
        BEGIN            
         SET @cnt = @cnt + 1            
         INSERT INTO #TempSelectionID            
         SELECT DISTINCT SelectionID,@cnt FROM #Temp_Employees             
         WHERE HiringStatusID  = 2            
          OR EmploymentProjectStatusMasterID in (4,5,7,8)   -----------  EmploymentProjectStatusMasterID = 8 (means 8 = Terminated)            
        END            
       ELSE IF (@EmployeesStatus = 2 ) --- Current Stage            
        BEGIN            
         SET @cnt = @cnt + 1            
         INSERT INTO #TempSelectionID            
         SELECT DISTINCT SelectionID,@cnt FROM #Temp_Employees             
         WHERE (HiringStatusID=2             
          AND EmploymentProjectStatusMasterID IN (1,10,11) )              
          OR EmploymentProjectStatusMasterID IN (4,5,7,8)    -----------  EmploymentProjectStatusMasterID = 8 (means 8 = Terminated)            
        END            
      END            
    END            
             
   IF (@InHouse = 1)            
     BEGIN             
  IF (@InHouseStatusID = 2)             
   BEGIN             
    SET @cnt = @cnt + 1             
    INSERT INTO #TempSelectionID             
    SELECT SelectionID,@cnt             
    FROM #Temp_Employees             
    WHERE HiringStatusID = 2 AND EmploymentProjectStatusMasterID in (1,10,11)             
    END             
  IF (@InHouseStatusID = 3)             
   BEGIN             
    SET @cnt = @cnt + 1             
    INSERT INTO #TempSelectionID             
    SELECT SelectionID,@cnt             
    FROM #Temp_Employees             
    WHERE HiringStatusID = 3            
   END             
  IF (@InHouseStatusID = 4)             
   BEGIN             
    SET @cnt = @cnt + 1             
    INSERT INTO #TempSelectionID             
    SELECT SelectionID,@cnt             
    FROM #Temp_Employees             
    WHERE EmploymentProjectStatusMasterID not in (1,10,11) AND HiringStatusID  in (2)             
   END             
 END               
             
   IF  (@IsPendingDocuments IS NOT NULL AND @IsPendingDocuments <> 0)            
    BEGIN            
     set @cnt = @cnt + 1            
     INSERT INTO #TempSelectionID            
     Select SelectionID,@cnt from #Temp_Employees Where TotalPendingDocument >0                 
    END            
                
   IF(@ContractTypeID IS NOT NULL AND @ContractTypeID <> 0)            
     BEGIN            
   SET @cnt = @cnt + 1            
   INSERT INTO #TempSelectionID            
   SELECT SelectionID,@cnt FROM #Temp_Employees             
   WHERE ContractTypeID = @ContractTypeID                 
  END            
   IF(@CandidateID IS NOT NULL AND @CandidateID <> 0)            
     BEGIN            
   SET @cnt = @cnt + 1            
   INSERT INTO #TempSelectionID            
   SELECT SelectionID,@cnt FROM #Temp_Employees             
   WHERE CandidateID = @CandidateID                     
  END            
   IF  (@RequirementID IS NOT NULL AND @RequirementID <> 0)            
     BEGIN            
              
   set @cnt = @cnt + 1            
   Insert into #TempSelectionID            
   Select SelectionID,@cnt from #Temp_Employees Where RequirementID = @RequirementID                 
  END            
   IF (@StartDate IS NOT NULL OR @StartDate<>'') AND (@EndDate IS NOT NULL OR @EndDate<>'') AND @EmployeesStatus<>5-- @EmployeesStatus 5 -- is for active head count in betweeb date range             
     BEGIN            
   SET @cnt = @cnt + 1            
   --@EmployeesStatus=All AND include terminated AND Duration > Joined + Ended during this time (in between, SD and ED)            
   IF @EmployeesStatus=1 AND @FilterID=2 ----@FilterID=2 -Include Terminated and  @EmployeesStatus=1 is ALL            
    BEGIN            
     INSERT INTO #TempSelectionID            
     SELECT SelectionID,@cnt FROM #Temp_Employees             
     WHERE CONVERT(VARCHAR(6),EmploymentStartDate,12) >=  CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)             
     AND CONVERT(VARCHAR(6),EmploymentEndDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)            
    END            
   --Past contract completed + only terminated + Duration > people ended during this time            
   ELSE IF @EmployeesStatus=3 AND @FilterID=1            
    BEGIN            
     INSERT INTO #TempSelectionID            
     SELECT SelectionID,@cnt FROM #Temp_Employees             
     WHERE EmploymentEndDate BETWEEN @StartDate AND @EndDate            
    END            
   ELSE            
    BEGIN            
     INSERT INTO #TempSelectionID            
     SELECT SelectionID,@cnt FROM #Temp_Employees             
     WHERE EmploymentStartDate BETWEEN @StartDate AND @EndDate            
    END            
                 
  END            
            
  END            
              
 ;WITH CTE AS(            
  SELECT ROW_NUMBER() OVER(PARTITION BY SelectionID ORDER BY SelectionID) RN, SelectionID             
  FROM #TempSelectionID            
 )            
 SELECT * INTO #TempSelectionIDtest FROM CTE WHERE rn=@cnt            
    --select COUNT(1) from #TempSelectionIDtest            
             
 SELECT S.SelectionID            
  ,SS.ActionID            
  --Candidate Details            
  ,CM.CandidateID            
  ,CM.FirstName            
  ,CM.LastName            
  ,CM.Email            
  ,SSN=CASE WHEN HBDC.ApplicableSSN IS NULL THEN CM.SSN ELSE HBDC.ApplicableSSN END               
  ,CandiAddres.StateShortName            
  ,CandiAddres.StateName            
  ,CandiAddres.CityName                
  ,CandiAddres.ZIPCode            
  ,ConsultantAddress=CandiAddres.BaseAddress            
  ,ContactNumber=CONCAT(NULLIF(CONCAT(CM.Home,CHAR(44)),''), NULLIF(CONCAT(CM.Mobile,CHAR(44)),''), NULLIF(CONCAT(CM.Work,CHAR(44)),''))             
  ,VM.VisaName            
  ,CV.VisaExpiryDate            
  ,VisaNote=ISNULL(CV.VisaNote,'-')            
  ,CandidateFlag = ISNULL((SELECT TOP 1 FM.FlagName FROM CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID WHERE f.CandidateID = CM.CandidateID AND f.FlagID = 19),'-')            
  ,CandidatePortal = ISNULL((SELECT TOP 1 PNM.PortalNameText             
   FROM CandidatePortal CPL WITH(NOLOCK)             
    INNER JOIN PortalNameMaster PNM WITH(NOLOCK)             
     ON pnm.PortalNameID = CPL.PortalNameID              
    WHERE CPL.CandidateID = CM.CandidateID),'-')            
  --Requirements Details            
  ,RM.RequirementID            
  ,RM.RequirementCode            
  ,JTM.JobTitleText            
  ,CL.ClientID            
  ,CL.ClientName            
  ,CCT.ClientContactName                
  ,WorkLocation=CASE WHEN RM.IsRemoteLocation=1 AND RMAddress.AddressID IS NULL THEN 'Remote' ELSE RMAddress.BaseAddress END            
  ,WorkCityName=RMAddress.CityName            
  ,WorkStateName=RMAddress.StateName            
  ,WorkStateShortName=RMAddress.StateShortName            
  ,WorkZIPCode=RMAddress.ZIPCode            
  ,AccountManager=AM.DisplayUserName            
  ,RequirementCategory=CatM.CategoryName-- Added by Nehal for Export            
  ,HiringManager=Isnull(chms.ClientHiringManagerName,'Pending')            
  ,HiringManagerEmail=chms.Email            
  ,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')             
            
  --Offer Accepted and employment Details            
  ,OfferAcceptedStartDate=CONVERT(VARCHAR(12),OAM.OfferAcceptedStartDate,101)            
  ,OfferAcceptedEndDate=CONVERT(VARCHAR(12),ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate),101)             
  ,OAM.OfferAcceptedID            
  ,EOTxn.EmploymentOATXNID              
  ,PendingDocument=STUFF(            
    (SELECT  '-**-' + vcd.DocumentName            
      FROM vw_ConsultantPendingDocument  vcd             
      WHERE vcd.ContractTypeID=OAM.ContractTypeID            
      AND vcd.ClientID=CL.ClientID            
      AND vcd.ClientDocumentOnContractID NOT IN            
      (SELECT ISNULL(ClientDocumentOnContractID,0)             
      FROM ClientHiringDocument CHM WITH(NOLOCK)            
       WHERE chm.EmploymentOATXNID=E.EmploymentOATXNID            
     )             
     FOR XML PATH ('')), 1, 0, '')            
  -- Added By Shailesh Desai ON 06 AUG 2019 For Audit Compliance Pending Document Count            
  ,AuditComplianceRem = (SELECT Count(1)            
        FROM ClientHiringDocument chm WITH(NOLOCK)            
        WHERE (IsDocumentVerified IS NULL OR IsDocumentVerified = 0)            
         AND chm.EmploymentOATXNID = E.EmploymentOATXNID)            
  ,AuditDocCount = (SELECT Count(1)            
        FROM ClientHiringDocument chm1 WITH(NOLOCK)            
    WHERE chm1.EmploymentOATXNID = E.EmploymentOATXNID)               
  ,IsEligibleHealthInsurance=convert(BIT,CASE WHEN ( DATEADD(DAY,90,E.EmploymentStartDate)<=GETDATE()) THEN 1 ELSE 0 END )            
  ,BillRateFromClient=ISNULL(CONVERT(VARCHAR(12),E.BillRate),'0.00')-- +'/'+PRM.PayRateTypeText,'0.00/Hourly')            
  ,PayRateToCandidate=ISNULL(CONVERT(VARCHAR(12),E.PayRate),'0.00')-- +'/'+PRM.PayRateTypeText,'0.00/Hourly')            
  ,PRM.PayRateTypeText            
  ,EmploymentStartDate=CONVERT(VARCHAR(12),E.EmploymentStartDate,101)            
  ,EmploymentExpectedEndDate=CONVERT(VARCHAR(12),enddate.EEDate,101)             
  ,SickLeaveActCityOrState=CASE WHEN slc.SickCity IS NULL THEN             
    slc.SickState             
   ELSE            
    slc.SickCity            
   END             
  ,SickLeaveActTotalMinute=(SELECT STR(SUM(CAST(QB_Total_Minutes AS FLOAT))/60/slc.DaysafterHours,6,2)             
   FROM QuickBookTimesheetMaster QB where             
       Qb.QB_Employee_Id=EM.QB_Employee_Id            
      AND CONVERT(DATETIME,QB_Txn_Date,101) >= CONVERT(DATETIME,e.EmploymentStartDate,101)            
      AND CONVERT(DATETIME,QB_Txn_Date,101) <= CONVERT(DATETIME,enddate.EEDate,101)            
      AND CONVERT(DATETIME,QB_Txn_Date,101)>= slc.SickleaveStartDate                AND DATEDIFF(DAY, e.EmploymentStartDate, GETDATE()) >=slc.SLAfterDaysOfEmployement            
      AND CONVERT(DATETIME,QB_Txn_Date,101) >=CONVERT(DATETIME,e.EmploymentStartDate + slc.SLAfterDaysOfEmployement,101)            
     )             
  ,FlagID=(SELECT FlagID AS EEDate FROM CandidateFlag CF WITH(NOLOCK)             
   WHERE cf.FlagID=6 AND cf.CandidateID=cm.CandidateID )  ---------- Eligible for 401K -------            
  ,ESD.SupervisorName              
  ,DateOfBirth=CASE WHEN 1900=DATEPART(YEAR,cm.Birthdate) THEN             
    CONVERT(VARCHAR(5),cm.Birthdate,101)             
   ELSE              
    CONVERT(VARCHAR(12),cm.Birthdate,101)              
   END            
  ,E.EmploymentID                
  ,GenderText=ISNULL(GM.GenderText,'--') -- Added by Shailesh D for Export            
  ,HumanRaceText=ISNULL(HRM.HumanRaceText,'--') -- Added by Shailesh D for Export            
  ,TenureYear=ISNULL(CAST((DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())/12) as varchar),0)            
  ,TenureMonth=ISNULL(CAST((DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())%12) AS VARCHAR),0)            
  ,OnBoardingExecutive=ISNULL(OBETUser.DisplayUserName,'--')            
  ,TotalCount=COUNT(1)OVER()             
  ,IsWorkingRemote =ISNULL((SELECT TOP 1 IsRemote from EmploymentRemoteDetails WITH(NOLOCK) where EmploymentOATXNID=EOTxn.EmploymentOATXNID AND IsRemote=1 AND CAST(RemoteEndDate AS DATE) >= CAST(GETDATE() AS DATE) Order by CreatedOrModifiedDate DESC),0) 
  
-- Added By Sweta Rana - COVID-19            
  ,JT.JobTypeID            
  ,RangamCaresUser.RangamCaresUserName              
  ,RCTeamMemberID=ISNULL(RCMember.RCTeamMemberID,RangamCaresUser.RangamCareID)               
  ,ContractType=CTM.ContractTypeText             
  ,ADP.AssociateOID         
  ,dbo.udf_UnsubscribeFromSMS(CM.CandidateID) as UnsubscribeFromSMS          
 FROM #TempSelectionIDtest C            
 INNER JOIN Selection S WITH(NOLOCK) on c.SelectionID=s.SelectionID                
 INNER JOIN SingleSelection SS WITH(NOLOCK) on S.SelectionID=SS.SelectionID and S.CompanyID= SS.CompanyID           
 INNER JOIN CandidateMaster CM WITH(NOLOCK) on CM.CandidateID=S.CandidateID            
 LEFT OUTER JOIN CandidateContactTxn CandiCT             
 ON CandiCT.CandidateID=CM.CandidateID            
 LEFT OUTER JOIN Beta_vw_AddressDetail CandiAddres WITH(NOLOCK)             
  ON CandiAddres.AddressID=CandiCT.AddressID            
 LEFT JOIN CandidateVisa CV WITH (NOLOCK)            
  ON CV.CandidateID = CM.CandidateID            
 LEFT JOIN VisaMaster VM WITH (NOLOCK)             
  ON VM.VisaID = CV.VisaID            
             
 INNER JOIN RequirementMaster RM WITH(NOLOCK)             
  ON S.RequirementID=RM.RequirementID            
 INNER JOIN JobTitleMaster JTM WITH(NOLOCK)             
  ON JTM.JobTitleID=RM.JobTitleID            
 INNER JOIN ClientMaster CL WITH(NOLOCK)            
  ON RM.ClientID=CL.ClientID            
 LEFT JOIN (      
  select ch.clientID ,CH.RangamCareID      
  ,Row_Number() over( partition by ClientID order by clientID ASC)RowNum       
  ,RangamCaresUserName=Rcares.DisplayUserName      
     from ClientHolding CH WITH (NOLOCK)      
  LEFT JOIN UserMaster Rcares WITH (NOLOCK) ON Rcares.UserID= CH.RangamCareID        
         
  )RangamCaresUser  on RangamCaresUser.clientID=RM.ClientID and rownum=1       
 LEFT JOIN RequirementLocation RL WITH (NOLOCK)              
  ON rl.RequirementID=s.RequirementID            
 LEFT JOIN Beta_vw_AddressDetail RMAddress WITH(NOLOCK)            
  ON RMAddress.AddressID=RL.AddressID            
 INNER JOIN CategoryMaster CatM WITH (NOLOCK)            
  ON CatM.CategoryID = RM.CategoryID             
 LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK)            
  ON RVM.RequirementID = RM.RequirementID            
 LEFT OUTER JOIN RequirementUserTxn RUM WITH(NOLOCK)            
  ON RUM .RequirementID = RM.RequirementID            
 LEFT OUTER JOIN UserMaster AM WITH(NOLOCK)             
  ON AM.UserID = RUM.AccountManager            
 LEFT OUTER JOIN ClientContactTxn CCT WITH(NOLOCK)            
  ON CCT.ClientContactTxnID = RVM.ClientContactTxnID            
 LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID             
    FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK)             
    GROUP By RequirementID                
   )hiring on hiring.RequirementID=rm.RequirementID            
   left join ClientHiringManagerMaster chms with(nolock)            
    on chms.ClientHiringManagerID=hiring.ClientHiringManagerID            
 INNER JOIN MultipleSelection MS WITH(NOLOCK)            
  ON MS.SelectionID=S.SelectionID            
 INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)            
  ON OAT.MultipleSelectionID=MS.MultipleSelectionID            
 INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)            
  ON OAM.OfferAcceptedID=OAT.OfferAcceptedID            
 LEFT JOIN HiringBackgroundAndDrugCheck HBDC WITH (NOLOCK)            
  ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID            
 LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)            
  ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID            
 LEFT OUTER JOIN Employment E WITH(NOLOCK)            
  ON EOTxn.EmploymentOATXNID=E.EmploymentOATXNID            
 LEFT OUTER JOIN PayRateTypeMaster PRM WITH(NOLOCK)            
  ON PRM.PayRateTypeID = e.PayRateTypeID            
 INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)            
  ON HSM.HiringStatusID=OAM.HiringStatusID            
 LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)            
  ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID            
 LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)                
  ON ESD.EmploymentOATXNID = EOTxn.EmploymentOATXNID            
 INNER JOIN EmploymentMaster EM WITH (NOLOCK)            
  ON em.EmploymentMasterID=EOTxn.EmploymentMasterID            
 LEFT OUTER JOIN (            
   SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate            
   FROM EmploymentEnd ED WITH(NOLOCK)             
   WHERE ModifiedDate = (SELECT MAX(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)            
     WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)            
     GROUP BY ED.EmploymentOATXNID             
  ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID            
 --For on boarding executive            
 LEFT JOIN OnBoardingExecutiveTxn OBETxn WITH(NOLOCK)            
    ON OBETxn.OfferAcceptedID=OAM.OfferAcceptedID            
   LEFT JOIN UserMaster OBETUser WITH(NOLOCK)            
    ON OBETUser.UserID=OBETxn.UserID          
 --END of on boarding executive            
 LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK)            
  ON HRM.HumanRaceID=E.HumanRaceID -- Added by Shailesh D for Export               
 LEFT JOIN GenderMaster GM WITH (NOLOCK)            
  ON GM.GenderID=E.GenderID    -- Added by Shailesh D for Export            
 LEFT OUTER JOIN Beta_vw_SickLeaveAct slc ON slc.StateID=(            
  CASE WHEN (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE CityID=RMAddress.CityID)=0             
   AND (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE CityID=RMAddress.CityID)=0 THEN            
      RMAddress.StateID            
    ELSE 0            
   END)             
   OR (slc.CityID=CASE WHEN RMAddress.StateID=35 OR RMAddress.StateID=35 THEN            
    35            
   ELSE             
    CASE WHEN (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE CityID=RMAddress.CityID)=0             
     AND (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE StateID=RMAddress.StateID)=0            
     AND RMAddress.CityID=slc.CityID             
     THEN             
      RMAddress.CityID            
    ELSE            
     CASE WHEN (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE CityID=RMAddress.CityID)!=0             
       AND  RMAddress.CityID<>slc.CityID THEN             
      CASE WHEN (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE StateID=RMAddress.StateID)!=0            
       AND (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE StateID=RMAddress.StateID)!=0 then             
        NULL            
       ELSE            
        RMAddress.CityID                   
       END            
     ELSE            
      RMAddress.CityID            
     END            
    END            
   END)            
    LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON RM.JobTypeID=JT.JobTypeID            
    LEFT JOIN (SELECT MAX(RCTeamMemberID) as RCTeamMemberID,EmploymentOATXNID FROM RCCaseMaster WITH(NOLOCK)            
  GROUP BY EmploymentOATXNID            
  )RCMember ON RCMember.EmploymentOATXNID=EOTxn.EmploymentOATXNID            
 LEFT JOIN ContractTypeMaster CTM WITH(NOLOCK) ON OAM.ContractTypeID=CTM.ContractTypeID                                  
 LEFT JOIN OnboardProcessToAdpTxn ADP WITH(NOLOCK) ON ADP.OfferAcceptedID=OAM.OfferAcceptedID            
 WHERE EOTxn.EmploymentOATXNID IS NOT NULL             
 AND ((@StateID>0 AND  CandiAddres.StateID=@StateID) OR (@StateID=0 AND 1=1))             
 --AND (@IsRedeployment > 0 AND (S.CandidateID in (Select CandidateId from [dbo].[VW_Hired] GRoup by CandidateID having Count(1)> 1             
 --      AND (CAST(enddate.EEDate as date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as Date)            
 --       OR CAST(E.EmploymentStartDate as Date ) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as Date))))            
 --       OR (@IsRedeployment=0 AND 1=1))            
 --AND ((@IsExtension > 0             
 --  AND EOTxn.EmploymentOATXNID in (            
 --    SELECT EmploymentOATXNID              
 --    FROM EmploymentEnd ED WITH(NOLOCK)             
 --    GROUP BY ED.EmploymentOATXNID  having Count(EmploymentExpectedEndDate) > 1)             
 --  AND EXISTS (SELECT 1 from Employment  E WITH(NOLOCK) Where IsExtensionReceived = 1 AND EOTxn.EmploymentOATXNID = E.EmploymentOATXNID             
 --      AND CAST(ExtensionReceivedOn as date)  BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as Date)            
 --     ))             
 --     OR (@IsExtension=0 AND 1=1))            
 ORDER BY             
 CASE WHEN @OrderBy = 'sDate'            
  AND @SortBy = 0 THEN OAM.OfferAcceptedStartDate END ASC            
 ,CASE WHEN @OrderBy = 'sDate'            
  AND @SortBy = 1 THEN OAM.OfferAcceptedStartDate END DESC            
             
 ,CASE WHEN @OrderBy = 'eDate'            
  AND @SortBy = 0 THEN ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) END ASC            
 ,CASE WHEN @OrderBy = 'eDate'            
  AND @SortBy = 1 THEN ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) END DESC            
             
 ,CASE WHEN @OrderBy = 'client'            
  AND @SortBy = 0 THEN CL.ClientName END ASC            
 ,CASE WHEN @OrderBy = 'client'            
  AND @SortBy = 1 THEN CL.ClientName END DESC            
             
 ,CASE WHEN @OrderBy = 'jb'            
  AND @SortBy = 0 THEN RM.RequirementCode END ASC            
 ,CASE WHEN @OrderBy = 'jb'            
  AND @SortBy = 1 THEN RM.RequirementCode END DESC            
                
 ,CASE WHEN @OrderBy = 'Consultant'            
  AND @SortBy = 0 THEN CM.FirstName END ASC            
 ,CASE WHEN @OrderBy = 'Consultant'            
  AND @SortBy = 1 THEN CM.FirstName END DESC            
                
 ,CASE WHEN @OrderBy = 'State'            
  AND @SortBy = 0 THEN CandiAddres.StateName END ASC            
 ,CASE WHEN @OrderBy = 'State'            
  AND @SortBy = 1 THEN CandiAddres.StateName END DESC            
                
 ,CASE WHEN @OrderBy = 'Tenure'            
  AND @SortBy = 0 THEN (DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())/12) END ASC            
 ,CASE WHEN @OrderBy = 'Tenure'            
  AND @SortBy = 1 THEN (DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())/12) END DESC            
            
    ,CASE WHEN @OrderBy = 'OBE'            
  AND @SortBy = 0 THEN OBETUser.DisplayUserName END ASC            
 ,CASE WHEN @OrderBy = 'OBE'            
  AND @SortBy = 1 THEN OBETUser.DisplayUserName END DESC            
                
             
               
 --ORDER BY OAM.OfferAcceptedStartDate DESC ---OAM.CreatedDate DESC--, OAM.ModifiedDate DESC            
 OFFSET @firstRecord ROWS            
 FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);            
             
 drop table #Temp_Employees              
 drop table  #TempSelectionID              
 drop table  #TempSelectionIDtest            
            
              
  SET NOCOUNT OFF            
 END TRY                   
 BEGIN CATCH            
   EXEC uspErrorHandling             
 END CATCH;            
END

GO

