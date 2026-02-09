  
  
  
        
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Overall_Program_Activities_TotalTrained]               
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
                
   DECLARE @TotalTrainingCompleted INT= 0;               
                 
  ;WITH CTE1 AS (              
              
 SELECT DISTINCT CHM.ClientHiringmanagerID              
  FROM ClientHiringManagerMaster CHM WITH (NOLOCK)              
    INNER JOIN ClientMaster CM with (NOLOCK) ON CM.ClientID = CHM.ClientID              
    INNER JOIN HiringManagerTrainingTxn HMT WITH (NOLOCK) ON HMT.ClientHiringManagerID = CHM.ClientHiringManagerID AND HMT.HASCOMPLETED=1              
    LEFT OUTER JOIN ClientHiringManagerContactTxn catxn  WITH (NOLOCK) ON catxn.ClientHiringManagerID = CHM.ClientHiringManagerID              
    LEFT OUTER JOIN vw_AddressDetail ReqLocation  WITH (NOLOCK)  ON ReqLocation.AddressID= catxn.AddressID              
    LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID=CHM.DepartmentID                  
   WHERE              
     CM.CompanyID = @CompanyID and CM.ClientID = @ClientID             
         AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND DM.DepartmentID = @DepartmentID)              
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))               
      AND ((@LocationID IS NOT NULL              
                        AND ReqLocation.StateID IN              
                        (              
            SELECT CAST(Data AS INT)              
                          FROM dbo.Split(@LocationID, ',')              
                        )) OR (@LocationID IS NULL AND 1 = 1))              
      GROUP BY CHM.ClientHiringmanagerID             
      )              
   --Total training completed          
  SELECT @TotalTrainingCompleted = (SELECT DISTINCT COUNT(ClientHiringmanagerID) OVER () TotalCount FROM CTE1);              
              
   SELECT @TotalTrainingCompleted              
              
   SET NOCOUNT OFF;              
       END TRY              
         BEGIN CATCH                         
   EXEC uspErrorHandling;              
         END CATCH;              
     END;

GO

