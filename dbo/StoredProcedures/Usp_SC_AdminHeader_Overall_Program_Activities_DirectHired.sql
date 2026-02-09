  
  
  
  
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Overall_Program_Activities_DirectHired]         
--===========================================================        
--Author  : Haresh Kyada        
--Created On : 22 SEPT 2022        
--Description : Get overall activities count for employer program dashboard        
--===========================================================        
/*----------------------------------------------------------------------------------------------------      
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.      UpdatedDate              UpdatedBy                  Description      
1.         26-Apr-2024            Ravisha                    Add CostCenterNumber parameter and change logic as per SA      
2.         04-June-2025             Brijesh                    Pfizer dashboard issue resolved  
3.		   05-Dec-2025				Ravisha					   added check for null for @LocationID              
  
----------------------------------------------------------------------------------------------------      
*/      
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
                    
             DECLARE @tmpLocation TABLE(LocationID INT);        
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
     SET @LocationID = NULL               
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
         
              IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )        
                BEGIN        
     INSERT INTO @tmpLocation(LocationID)                    
                            SELECT CAST(Data AS INT)                    
                            FROM dbo.Split(@LocationID, ',');     
                END     
      
   --        DECLARE @PfizerID INT=0    
   -- select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;   
    DECLARE @TotDirectHired INT= 0;         
           
             --Total Direct Hired Count        
          SELECT @TotDirectHired = COUNT(0)        
             FROM [VW_DIrectHired] dh WITH(NOLOCK)        
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = dh.CityID        
             WHERE dh.ActionID = 7        
                   AND dh.ContractTypeID = 7        
                   AND dh.actionTaken = 7         
                   AND dh.EmploymentProjectStatusMasterID IN(15)        
                  AND dh.HiringStatusID = 2     
         AND dh.CompanyID = @CompanyID                              
        and  dh.ClientID = @ClientID     
                  AND (((@RequirementID IS NULL        
                         OR @RequirementID = 0)        
                        AND 1 = 1)        
                       OR ((@RequirementID IS NOT NULL        
                            AND @RequirementID > 0)        
                           AND dh.RequirementID = @RequirementID))        
                 AND dh.StatusID <> 10        
      AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND dh.DepartmentID = @DepartmentID)        
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))        
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND dh.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))     
      AND ((@LocationID IS NOT NULL        
                  AND dh.StateID IN        
                  (        
     SELECT CAST(Data AS INT)        
                    FROM dbo.Split(@LocationID, ',')        
    )) OR (@LocationID IS NULL AND 1 = 1))         
        
    SELECT @TotDirectHired        
        
    SET NOCOUNT OFF;        
         END TRY        
         BEGIN CATCH        
             EXEC uspErrorHandling;        
         END CATCH;        
     END;

GO

