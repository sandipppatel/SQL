  
  
    
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Overall_Program_Activities_SupportVolunteer]         
--===========================================================        
--Author  : Ravisha Joshi        
--Created On : 29 Apr 2024        
--Description : Get overall activities count for employer program dashboard        
--===========================================================        
@LocationID VARCHAR(2000)=NULL,        
@StartDate DATETIME=NULL,        
@EndDate DATETIME=NULL,        
@CompanyID INT=0,        
@ClientID INT=0,        
@RequirementID INT=0,        
@DepartmentID INT=0,      
@CostCenterNumber VARCHAR(100) = NULL      
AS        
     BEGIN        
         BEGIN TRY        
             SET NOCOUNT ON;        
             --SET @EndDate = DATEADD(ms, 86399997, @EndDate);        
                    
             --DECLARE @tmpLocation TABLE(LocationID INT);        
    IF @RequirementID IS NULL        
    BEGIN        
     SET @RequirementID=0        
    END        
   IF @DepartmentID IS NULL        
    BEGIN        
     SET @DepartmentID=0        
    END        
    
	IF @LocationID = ''              
    BEGIN              
     SET @LocationID = NULL;              
    END 

    IF(@StartDate IS NULL)        
    BEGIN        
     SET @StartDate=GETDATE()        
    END        
   IF(@EndDate IS NULL)        
    BEGIN        
     SET @EndDate=GETDATE()        
    END        
        
   SET @StartDate =DATEADD(D, DATEDIFF(d, 0, @StartDate), 0)             
   SET @EndDate = DATEADD(ms, 86399997, @EndDate);        
          
   DECLARE @TotalSupportVolunteers INT= 0;         
            
     --Total Concluded Candidates Count        
     SELECT @TotalSupportVolunteers =  COUNT(DISTINCT CMM.CommunityMemberID)        
        FROM CommunityMemberMaster CMM        
  INNER JOIN CommunityMemberRoleTxn CRT WITH(NOLOCK) ON CMM.CommunityMemberID = CRT.CommunityMemberID        
  INNER JOIN CommunityRoleMaster CRM WITH(NOLOCK) ON CRT.CommunityRoleID = CRM.CommunityRoleID         
  INNER JOIN CommunityMemberActivation CMA WITH(NOLOCK) ON CMM.CommunityMemberID = CMA.CommunityMemberID        
  INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK) ON CCMT.CommunityMemberID = CMM.CommunityMemberID        
  INNER JOIN CommunityClient CC WITH(NOLOCK) ON CC.CommunityClientID = CCMT.CommunityClientID        
  INNER JOIN ClientMaster C WITH(NOLOCK) ON C.ClientID = CC.ClientID        
  INNER JOIN ClientStatusTxn CST WITH(NOLOCk) ON CST.ClientID = C.ClientID        
  LEFT JOIN CommunityMemberLocation CML WITH (NOLOCK) ON CML.CommunityMemberID = CMM.CommunityMemberID        
  LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK) ON CMD.CommunityMemberID = CMM.CommunityMemberID        
  LEFT JOIN DepartmentMaster DM WITh(NOLOCK) ON DM.DepartmentID = CMD.CommunityMemberDepartmentID        
  WHERE CRM.IsActive = 1 AND CMA.IsActive = 1 AND CCMT.IsActive = 1 AND CC.IsActive = 1        
  AND C.IsActive = 1 AND CST.ClientStatusMasterId = 2 AND     
  c.CompanyID = @CompanyID and  
   (((@ClientID is not null and @ClientID <> 0  ) and C.ClientID = @ClientID ) OR ((@ClientID is null or @ClientID = 0) and 1=1))         
   AND ((@LocationID IS NOT NULL AND CML.StateID IN ( SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))) OR (@LocationID IS NULL AND 1 = 1))        
    AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND DM.DepartmentID = @DepartmentID)        
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))      
      AND ((@LocationID IS NOT NULL            
                  AND CML.StateID IN            
                  (            
     SELECT CAST(Data AS INT)            
                    FROM dbo.Split(@LocationID, ',')            
                  )) OR (@LocationID IS NULL AND 1 = 1))    
  
   SELECT @TotalSupportVolunteers        
         SET NOCOUNT OFF;        
         END TRY        
         BEGIN CATCH        
             EXEC uspErrorHandling;        
         END CATCH;        
     END;

GO

