
  
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_TotalAssignmentsCompleted]   
/*  
============================================================================================
 Author       : Haresh Kyada  
 Created On   : 02/08/2022  
 Description  : AdminHeader - Total Assignments Completed  
============================================================================================

 Change History:
 | SrNo | UpdatedBy | UpdatedOn     | Comment                                                   |
 |------|-----------|---------------|-----------------------------------------------------------|
 | 1    | Brijesh   | 09/06/2025    | Replaced StatusID <> 7 with 10 (Pipeline)                |
 | 2    | Haresh Kyada | 06/08/2025 | Added Pfizer ClientID-based conditional filter logic     |
 Pfizer ClientID Logic:
 1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.
 2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).
 3. Else (for other clients), allow all (1 = 1).
 4. Ensure RM.ClientID = @ClientID always.
============================================================================================
*/
@PageNo INT= 1,  
@PageSize INT= 20,  
@ClientID INT= 0,  
@RequirementID INT= 0,  
@DepartmentID INT= 0,  
@StartDate DATETIME= NULL,  
@EndDate DATETIME= NULL,  
@LocationID VARCHAR(2000)= NULL,  
@CompanyID INT= 0,  
@OrderBy VARCHAR(20) = 'RequirementCode',  
@SortBy BIT = 0 --Asc=0 ,desc=1  
,@SearchText VARCHAR(150)='""'  
,@FilterText VARCHAR(250)=NULL  
AS  
     BEGIN  
         BEGIN TRY  
   SET NOCOUNT ON;  
            DECLARE @firstRecord INT;  
     
   DECLARE @WithDate INT=1;  
  
  
       DECLARE @PfizerID INT=0
			 select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1  

    
  DECLARE @tblCondition as table(id int,data varchar(50))  
  DECLARE @Condition INT,@ColumnName varchar(50),@Value varchar(50)  
  
  INSERT INTO @tblCondition (ID,data)  
  SELECT id,data FROM dbo.split(@FilterText,'_')   
    
  SELECT @Condition=data FROM @tblCondition WHERE Id=2  
  SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1  
  SELECT @Value=data FROM @tblCondition  WHERE Id=3  
      
  IF (@SearchText is null)  
   BEGIN  
    SET @SearchText='""'  
   END  
  IF(@Value IS NULL)  
   BEGIN  
    SET @Value='""'  
   END  
  ELSE  
   BEGIN  
    SET @Value='"'+@value+'"'  
   END  
  
  
   IF @PageSize IS NULL  
    BEGIN  
                    SET @PageSize = 10;  
                END;  
               
            SET @firstRecord = (@pageNo - 1) * @pageSize;  
               
   DECLARE @tmpLocation TABLE(LocationID INT);  
   IF @RequirementID IS NULL AND @EndDate IS NULL  
    BEGIN  
     SET @RequirementID=0  
    END  
   IF @DepartmentID IS NULL  
    BEGIN  
     SET @DepartmentID=0  
    END  
  
   IF(@StartDate IS NULL AND @EndDate IS NULL )  
    BEGIN  
     SET @WithDate=0  
    END  
   ELSE  
    BEGIN  
     SET @StartDate =DATEADD(D, DATEDIFF(d, 0, @StartDate), 0)       
     SET @EndDate = DATEADD(ms, 86399997, @EndDate);  
    END  
  
     
              
            IF @CompanyID = 0 OR @CompanyID IS NULL  
    BEGIN  
                    SET @CompanyID = 1;  
                END;  
       
   IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )  
                BEGIN  
                    INSERT INTO @tmpLocation(LocationID)  
                    SELECT SM.StateID FROM dbo.Udf_SC_Split(@LocationID, ',') a  
     INNER JOIN statemaster sm WITH(NOLOCK)  
      ON sm.statename=a.data  
                END  
            ELSE  
                BEGIN  
                    INSERT INTO @tmpLocation(LocationID)  
     SELECT StateID FROM StateMAster WITH (NOLOCK)  
                END  
  
  
       
              
   ;WITH CTE AS (SELECT DISTINCT   
      hh.[ClientName]  
      ,hh.[VendorManager]  
      ,hh.[ContactNumber]  
      ,hh.[RequirementCode]  
      ,hh.[RequirementID]  
      ,hh.[JobTitleText]  
      ,hh.[CandidateID]  
      ,hh.[CandidateName]  
      ,hh.[Email]  
      ,hh.[Home]  
      ,hh.[Mobile]  
      ,hh.[Fax]  
      ,hh.[Work]  
      ,hh.[WorkExt]  
      ,hh.[ActionTakenDate]  
      ,hh.[CurrentAction]  
      ,hh.[SubmissionStatus]  
      ,hh.[AccountManager]  
      ,hh.[ProjectStatusComment]  
      ,hh.[EmploymentProjectStatusText]  
      ,hh.[AnticipatedDate]  
      ,hh.[ClientJobCode]  
      ,hh.[HiringManagers]  
      ,hh.[HiringManagerLocations]  
      ,hh.[HiringManagerDepartments]  
      ,hh.[StatusID]  
      ,hh.[EEDate]  
      ,hh.[ModifiedDate]  
      ,hh.[EmpCreatedDate]  
      ,hh.[OfferAcceptedEndDate]  
      ,hh.[OfferAcceptedStartDate]  
      ,hh.[EmploymentProjectStatusMasterID]  
      ,hh.[CostCenterNumber]  
      ,hh.[DepartmentID]  
      ,hh.[StateID]  
      ,hh.[ClientID]  
      ,hh.[ActionID]  
      ,hh.[ActionTaken]  
      ,hh.[HiringStatusID]  
      ,hh.[EmploymentStartDate]        
      ,hh.[EmployeeSID]  
      ,hh.[TransferredToRequirementCode]  
      ,hh.[TransferredReqDtlCreatedDate]  
      ,hh.[TransferredToRequirementID]  
      ,hh.[SubmittedBy]  
      ,HireType=CASE WHEN hh.ContractTypeID = 1 THEN 'Direct' ELSE 'Contingent' END  
      ,ProjectStartDate=ISNULL(EmploymentStartDate,ISNULL(OfferAcceptedStartDate, ''))   
      ,SupportProvider=ISNULL(dbo.Udf_SC_GetCandidateSourceName(CandidateID),'--')  
      ,RequirementLocation  
      ,Location  
      ,hh.MultipleSelectionID  
    FROM vw_SC_Hired hh  
     INNER JOIN @tmpLocation tt ON tt.LocationID = hh.StateID  
     INNER JOIN RequirementMAster RM WITH(NOLOCK) ON RM.RequirementID=hh.RequirementID  
     INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID  
    WHERE StatusID <> 10  
    AND ((@WithDate=0 AND 1 = 1)  
                 OR (((CAST(ISNULL(EmploymentStartDate, OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE))  
     AND (CAST(ISNULL(EEDate, ISNULL(hh.ModifiedDate, OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE)))  
    AND EmploymentProjectStatusMasterID IN(3)  
             AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID     

			   
                AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))        
    AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
      
    AND ((@SearchText='""' AND 1=1)  
     OR (@SearchText<>'""' AND Contains(RM.RequirementCode,@SearchText) AND Contains(JTM.JobTitleText,@SearchText)))  
    --for filtrabl grid option  
    AND ((@Value='""' AND 1=1)  
     OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JTM.JobTitleText,@value))  
     OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))  
       
     OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JTM.JobTitleText=@value)  
     OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)  
  
     OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JTM.JobTitleText<>@value)  
     OR (@Value<>'""' AND @Condition=10 AND @ColumnName='RequirementCode' AND Rm.RequirementCode<>@value)  
     )  
   )  
  
   SELECT COUNT(MultipleSelectionID) OVER() TotalCount, * FROM CTE  
            ORDER BY CASE   
    WHEN @OrderBy = 'RequirementCode'  
     AND @SortBy = 0  
     THEN RequirementCode  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'RequirementCode'  
     AND @SortBy = 1  
     THEN RequirementCode  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ClientJobCode'  
     AND @SortBy = 0  
     THEN ClientJobCode  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ClientJobCode'  
     AND @SortBy = 1  
     THEN ClientJobCode  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'JobTitleText'  
     AND @SortBy = 0  
     THEN JobTitleText  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'JobTitleText'  
     AND @SortBy = 1  
     THEN JobTitleText  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'Location'  
     AND @SortBy = 0  
     THEN Location  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'Location'  
     AND @SortBy = 1  
     THEN Location  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'HiringManagers'  
     AND @SortBy = 0  
     THEN HiringManagers  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'HiringManagers'  
     AND @SortBy = 1  
     THEN HiringManagers  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'CandidateName'  
     AND @SortBy = 0  
     THEN CandidateName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'CandidateName'  
     AND @SortBy = 1  
     THEN CandidateName  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'Mobile'  
     AND @SortBy = 0  
     THEN Mobile  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'Mobile'  
     AND @SortBy = 1  
     THEN Mobile  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ActionTakenDate'  
     AND @SortBy = 0  
     THEN ActionTakenDate  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ActionTakenDate'  
     AND @SortBy = 1  
     THEN ActionTakenDate  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'EmploymentProjectStatusText'  
     AND @SortBy = 0  
     THEN EmploymentProjectStatusText  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'EmploymentProjectStatusText'  
     AND @SortBy = 1  
     THEN EmploymentProjectStatusText  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ProjectStatusComment'  
     AND @SortBy = 0  
     THEN ProjectStatusComment  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ProjectStatusComment'  
     AND @SortBy = 1  
     THEN ProjectStatusComment  
    END DESC  
   OFFSET @firstRecord ROWS  
  
            SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

