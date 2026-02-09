  
  
  
      
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Overall_Program_Activities_Requisition]         
/*      
============================================================================================    
 Author       : Haresh Kyada      
 Created On   : 23-Feb-2025      
 Description  : AdminHeader - AdminHeader Concluded details      
============================================================================================    
    
 Change History:    
 -------------------------------------------------------------------------------------------    
 | SrNo | UpdatedDate | UpdatedBy     | Description                                         |    
 |------|-------------|---------------|-----------------------------------------------------|    
 | 1    | 26-Apr-2024 | Ravisha       | Added CostCenterNumber parameter and updated logic |    
 | 2    | 06-Aug-2025 | Haresh Kyada  | Added Pfizer ClientID-based conditional logic       |    
 Pfizer ClientID Logic:    
   1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.    
   2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).    
   3. Else (for other clients), allow all (1 = 1).    
   4. Ensure RM.ClientID = @ClientID always.    
    
  */      
@LocationID VARCHAR(2000)=NULL,        
@StartDate DATETIME=NULL,        
@EndDate DATETIME=NULL,        
@CompanyID INT=0,        
@ClientID INT=0,        
@RequirementID INT=0,        
@DepartmentID INT=0 ,      
@CostCenterNumber VARCHAR(100) = NULL      
AS        
     BEGIN        
         BEGIN TRY        
             SET NOCOUNT ON;        
    --         DECLARE @PfizerID INT=0      
    --select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;    
        
    IF @RequirementID IS NULL        
    BEGIN        
     SET @RequirementID=0        
    END        
   IF @DepartmentID IS NULL        
    BEGIN        
     SET @DepartmentID=0        
    END        
           
        
    IF(@StartDate IS NULL)        
    BEGIN        
     SET @StartDate=GETDATE()        
    END        
   IF(@EndDate IS NULL)        
    BEGIN        
     SET @EndDate=GETDATE()        
    END        
    IF @LocationID = ''
	BEGIN
		SET @LocationID = NULL;
	END
	
   SET @StartDate =DATEADD(D, DATEDIFF(d, 0, @StartDate), 0)             
   SET @EndDate = DATEADD(ms, 86399997, @EndDate);        
          
   DECLARE @OpenJobCount INT= 0,        
    @ClosedJobCount INT=0,        
    @TotActiveJobCount INT=0,        
    @newReqTotPos INT=0,        
    @newReqTotHired INT=0,        
    @newReqTotPositions INT=0;        
            
           
           --Open Jobs Count        
             
            SELECT @OpenJobCount = COUNT(1)      
   FROM dbo.[VW_SC_AdminHeader_RequirementPosition] DJ WITH(NOLOCK)       
     WHERE    
     dj.CompanyID = @CompanyID                                 
        and  dj.ClientID = @ClientID          
             
         AND (((@RequirementID IS NULL        
          OR @RequirementID = 0)        
         AND 1 = 1)        
        OR ((@RequirementID IS NOT NULL        
          AND @RequirementID > 0)        
         AND dj.RequirementID = @RequirementID)) -- end added to filter by client or requirement from dashboard as requested by vishmay bhai on 26th Mar 2020 by vaibhavi raval        
    AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND dj.DepartmentID = @DepartmentID)        
     OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))        
     AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND dj.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))        
     AND ((@LocationID IS NOT NULL        
        AND dj.StateID IN        
        (        
    SELECT CAST(Data AS INT)        
       FROM dbo.Split(@LocationID, ',')        
        )) OR (@LocationID IS NULL AND 1 = 1))        
     ;        
        
   --Closed Job Count        
   SELECT @ClosedJobCount = COUNT(RM.RequirementID)        
            FROM dbo.RequirementMaster RM WITH (NOLOCK)       
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID        
     AND RST.StatusID =2 AND RST.StatusID <> 10        
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID= RM.RequirementID                    
    INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID        
            WHERE RM.CompanyID = @CompanyID  
    AND  RM.ClientID = @ClientID          
                AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))        
    AND ((@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID) OR (@DepartmentID = 0 AND 1=1))       
  AND ((@LocationID IS NOT NULL        
        AND ReqLocation.StateID IN        
        (        
    SELECT CAST(Data AS INT)        
       FROM dbo.Split(@LocationID, ',')        
        )) OR (@LocationID IS NULL AND 1 = 1))      
    AND RD.CreatedDate>=@StartDate AND  RD.CreatedDate<=@EndDate             
    AND NOT EXISTS        
     ( SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK)        
                      WHERE PipeLinedRequirementID = RM.RequirementID)    
       AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))        
       ;        
        
   --Total Active Job        
   SELECT @TotActiveJobCount = COUNT(RM.RequirementID)        
            FROM dbo.RequirementMaster RM WITH (NOLOCK)                          
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID         
       INNER JOIN vw_SC_AdminHeader_RequirementLocation RLoc WITH (NOLOCK) ON RLoc.RequirementID = RM.RequirementID       
    INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID        
   WHERE RM.CompanyID = @CompanyID  
    AND  RM.ClientID = @ClientID             
    AND RD.CreatedDate>=@StartDate AND  RD.CreatedDate<=@EndDate             
    AND RST.StatusID IN (1,10)         
                AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))        
    AND ((@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID) OR (@DepartmentID = 0 AND 1=1))        
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber)     
  OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))        
          
   --Total New Positions        
        
    --Without Date Position count                     
            SELECT @newReqTotPos = ISNULL(SUM(dj.PositionsOpened), 0)                  
    FROM dbo.[VW_SC_Adminheader_RequirementPosition] DJ WITH(NOLOCK)      
      WHERE DJ.CompanyID = @CompanyID  
    AND  DJ.ClientID = @ClientID     
          AND (((@RequirementID IS NULL        
           OR @RequirementID = 0)        
          AND 1 = 1)        
         OR ((@RequirementID IS NOT NULL        
           AND @RequirementID > 0)        
          AND dj.RequirementID = @RequirementID)) -- end added to filter by client or requirement from dashboard as requested by vishmay bhai on 26th Mar 2020 by vaibhavi raval        
     AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND dj.DepartmentID = @DepartmentID)        
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))        
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND dj.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))        
      AND ((@LocationID IS NOT NULL        
         AND dj.StateID IN        
         (        
     SELECT CAST(Data AS INT)        
        FROM dbo.Split(@LocationID, ',')        
         )) OR (@LocationID IS NULL AND 1 = 1))        
              
                   
             --Without Date Hired count on open requirement                     
            SELECT @newReqTotHired = COUNT(DISTINCT wdh.MultipleSelectionID)        
       FROM [VW_SC_AdminHeader_WithoutDateHired] wdh WITH(NOLOCK)       
             WHERE wdh.CompanyID = @CompanyID  
    AND  wdh.ClientID = @ClientID        
       AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND wdh.DepartmentID = @DepartmentID)        
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))        
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND wdh.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))        
       AND (((@RequirementID IS NULL        
          OR @RequirementID = 0)        
         AND 1 = 1)        
           OR ((@RequirementID IS NOT NULL        
          AND @RequirementID > 0)        
            AND wdh.RequirementID = @RequirementID))        
      AND ((@LocationID IS NOT NULL        
         AND wdh.StateID IN        
         (        
     SELECT CAST(Data AS INT)        
        FROM dbo.Split(@LocationID, ',')        
         )) OR (@LocationID IS NULL AND 1 = 1))       
        
             SET @newReqTotPositions = @newReqTotPos - @newReqTotHired;            
           
    SELECT         
    @OpenJobCount AS TotOpenJobCount,        
    @newReqTotPositions AS TotalNewPositions,        
    @TotActiveJobCount AS TotActiveJobCount,            
    @ClosedJobCount as ClosedJobCount        
           
   SET NOCOUNT OFF;        
         END TRY        
         BEGIN CATCH        
             EXEC uspErrorHandling;        
         END CATCH;        
     END;

GO

