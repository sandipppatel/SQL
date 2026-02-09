  
  
  
      
 CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Overall_Program_Activities_Submission]           
--===========================================================          
--Author  : Ravisha          
--Created On : 29-Apr-2024          
--Description : Get overall activities count for employer program dashboard     
 /*    
 Srno.  UpdatedBy   UpdatedOn   Comment    
 1.   Brijesh    09-June-2025  Replaced StatusID <> 7 with 10 (Pipeline)    
 Change History:    
 -------------------------------------------------------------------------------------------    
 | SrNo | UpdatedDate | UpdatedBy     | Description                                         |    
 |------|-------------|---------------|-----------------------------------------------------|    
 | 2    | 09-June-2025 | Brijesh       |Replaced StatusID <> 7 with 10 (Pipeline)   |    
 | 3    | 06-Aug-2025 | Haresh Kyada  | Added Pfizer ClientID-based conditional logic       |    
 Pfizer ClientID Logic:    
	   1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.    
	   2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).    
	   3. Else (for other clients), allow all (1 = 1).    
	   4. Ensure RM.ClientID = @ClientID always.    
 | 3.	| 05-Dec-2025 |	Ravisha		  |   added check for null for @LocationID              
    
  */    
--===========================================================         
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
           
                    
             IF @CompanyID = 0          
                OR @CompanyID IS NULL          
                 BEGIN          
                     SET @CompanyID = 1;          
                 END;          
   DECLARE @Submission INT= 0;        
              
             
           --Submission Count          
               
            SELECT @Submission = COUNT(DISTINCT MS.MultipleSelectionID)           
     FROM [VW_SC_AdminHeader_SUBMISSION] MS WITH(NOLOCK)          
      INNER JOIN dbo.RequirementMaster AS RM WITH (NOLOCK) ON RM.RequirementID = MS.RequirementID           
      INNER JOIN dbo.RequirementStatusTxn AS RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID           
      LEFT OUTER JOIN dbo.vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID          
               WHERE MS.ActionTaken = 3 AND MS.SubmissionStatus = 2          
                   AND MS.ActionID = 3 AND RST.StatusID <> 10   
       AND RM.CompanyID = @CompanyID                                  
        and  RM.ClientID = @ClientID            
         AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND RM.DepartmentID = @DepartmentID)          
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))          
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))          
       AND (((@RequirementID IS NULL          
             OR @RequirementID = 0)          
                        AND 1 = 1)          
                       OR ((@RequirementID IS NOT NULL          
       AND @RequirementID > 0)          
                           AND RM.RequirementID = @RequirementID)) AND          
         ((@LocationID IS NOT NULL          
                            AND ReqLocation.StateID IN          
                            (          
                SELECT CAST(Data AS INT)          
                              FROM dbo.Split(@LocationID, ',')          
                            )) OR (@LocationID IS NULL AND 1 = 1))        
          
               
             
    SELECT @Submission AS Submission        
             
   SET NOCOUNT OFF;          
         END TRY          
         BEGIN CATCH          
             EXEC uspErrorHandling;          
         END CATCH;          
     END;

GO

