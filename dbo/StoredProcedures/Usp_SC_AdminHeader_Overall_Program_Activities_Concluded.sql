  
  
  
      
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Overall_Program_Activities_Concluded]           
/*      
============================================================================================    
 Author       : Haresh Kyada      
 Created On   : 23-Feb-2025      
 Description  : Get overall activities count for employer program dashboard     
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
@DepartmentID INT=0,        
@CostCenterNumber VARCHAR(100) = NULL        
AS          
     BEGIN          
         BEGIN TRY          
             SET NOCOUNT ON;          
             --SET @EndDate = DATEADD(ms, 86399997, @EndDate);          
    --              DECLARE @PfizerID INT=0      
    --select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;    
   
   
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
           
            IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )          
                BEGIN          
     INSERT INTO @tmpLocation(LocationID)                      
                            SELECT CAST(Data AS INT)                      
                            FROM dbo.Split(@LocationID, ',');       
                END         
                      
             IF @CompanyID = 0          
                OR @CompanyID IS NULL          
                 BEGIN          
                     SET @CompanyID = 1;          
                 END;      
         
   DECLARE @TotConcluded INT= 0;           
             
     --Total Concluded Candidates Count          
            SELECT @TotConcluded = COUNT(DISTINCT cc.MultipleSelectionID)          
             FROM [VW_SC_AdminHeader_ConcludedCandidates] cc WITH (NOLOCK)          
             LEFT JOIN @tmpLocation tt ON tt.LocationID = cc.CityID          
          
             WHERE cc.CompanyID = @CompanyID                               
    and  cc.ClientID = @ClientID             
         AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND cc.DepartmentID = @DepartmentID)          
       OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))          
       AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND cc.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))          
       AND (((@RequirementID IS NULL          
        OR @RequirementID = 0)          
                   AND 1 = 1)          
                   OR ((@RequirementID IS NOT NULL          
                   AND @RequirementID > 0)          
                   AND cc.RequirementID = @RequirementID))          
       AND ((@LocationID IS NOT NULL          
AND cc.StateID IN          
                  (          
     SELECT CAST(Data AS INT)          
                    FROM dbo.Split(@LocationID, ',')          
          )) OR (@LocationID IS NULL AND 1 = 1));          
          
   SELECT @TotConcluded          
          
   SET NOCOUNT OFF;          
         END TRY          
         BEGIN CATCH          
             EXEC uspErrorHandling;          
         END CATCH;          
     END;

GO

