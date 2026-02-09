  
  
  
  
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Overall_Program_Activities_ConvertToPerm]         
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
2.         06-June-2025            Brijesh                    Pfizer dashboard issue resolved  
3.		   05-Dec-2025				Ravisha					   added check for null for @LocationID              

----------------------------------------------------------------------------------------------------      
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
         
     --        IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )        
     --           BEGIN        
     --INSERT INTO @tmpLocation(LocationID)                    
     --                       SELECT CAST(Data AS INT)                    
     --                       FROM dbo.Split(@LocationID, ',');     
     --           END          
                    
             IF @CompanyID = 0        
                OR @CompanyID IS NULL        
                 BEGIN        
                     SET @CompanyID = 1;        
                 END;    
        
   DECLARE @TotConvertToPerm INT= 0;         
    --       DECLARE @PfizerID INT=0    
    --select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;   
   
            --Total Converted To Perm        
            SELECT @TotConvertToPerm = COUNT(0)        
             FROM [VW_SC_AdminHeader_DIrectHired] ctp WITH (NOLOCK)        
             WHERE ctp.ActionID = 7        
                   --AND OAM.ContractTypeID NOT IN(1)        
                   AND ctp.EmploymentProjectStatusMasterID in (9,14)  
                   AND ctp.actionTaken = 7        
                   AND ctp.HiringStatusID = 2     
                   AND ctp.CompanyID = @CompanyID                               
       and ctp.ClientID = @ClientID          
                   AND (((@RequirementID IS NULL        
                          OR @RequirementID = 0)        
                         AND 1 = 1)        
                        OR ((@RequirementID IS NOT NULL        
                             AND @RequirementID > 0)        
                            AND ctp.RequirementID = @RequirementID))        
                   AND ctp.StatusID <> 10        
       AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND ctp.DepartmentID = @DepartmentID)        
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))     
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND ctp.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))        
      AND ((@LocationID IS NOT NULL        
                  AND ctp.StateID IN        
                  (        
     SELECT CAST(Data AS INT)        
                    FROM dbo.Split(@LocationID, ',')        
                  )) OR (@LocationID IS NULL AND 1 = 1));      
        
    SELECT @TotConvertToPerm        
        
    SET NOCOUNT OFF;        
         END TRY        
  BEGIN CATCH        
             EXEC uspErrorHandling;        
         END CATCH;        
     END;

GO

