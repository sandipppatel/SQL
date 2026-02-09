  
      
      
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Overall_Program_Activities_Hired]                 
--===========================================================                
--Author  : Haresh Kyada                
--Created On : 20 SEPT 2022                
--Description : Get overall activities count for employer program dashboard                
--===========================================================                
/*----------------------------------------------------------------------------------------------------              
Update History :-              
----------------------------------------------------------------------------------------------------              
SrNo.                        UpdatedDate                    UpdatedBy                     Description              
1.                           25-Apr-2024					Ravisha                       Add cost center number              
2.							 09-June-2025					Brijesh						  Replaced StatusID <> 7 with 10 (Pipeline)        
3.							 05-Dec-2025					Ravisha						  added check for null for @LocationID              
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
     SET @LocationID = NULL               
    END        
 --DECLARE @PfizerID INT=0        
 --   select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;        
                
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
                
   DECLARE @TotHired INT = 0                
                    
   --Total Hired Count                 
           SELECT @TotHired = COUNT(DISTINCT vh.MultipleSelectionID)                
             FROM [VW_SC_Adminheader_Hired] vh WITH(NOLOCK)                     
     WHERE vh.HiringStatusID <> 3 AND vh.ActionID = 7 AND vh.HiringStatusID = 2                   
                   AND vh.ActionTaken = 7 AND                
     (vh.EmploymentProjectStatusMasterID IS NOT NULL               
     )                
        AND  vh.CompanyID = @CompanyID                                    
        AND vh.ClientID = @ClientID         
                   AND (((@RequirementID IS NULL                                    OR @RequirementID = 0)                
                         AND 1 = 1)                
                        OR ((@RequirementID IS NOT NULL                
                             AND @RequirementID > 0)                
                            AND vh.RequirementID = @RequirementID))                
                   AND vh.StatusID <> 10                
       AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND vh.DepartmentID = @DepartmentID)                
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))                
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND vh.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))                
      AND ((@LocationID IS NOT NULL                
                  AND vh.StateID IN                
                  (                
     SELECT CAST(Data AS INT)                
                    FROM dbo.Split(@LocationID, ',')                
                  )) OR (@LocationID IS NULL AND 1 = 1))                
                    
   SELECT @TotHired                
                   
   SET NOCOUNT OFF;                
         END TRY                
         BEGIN CATCH                
             EXEC uspErrorHandling;                
         END CATCH;                
     END;

GO

