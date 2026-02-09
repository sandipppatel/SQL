


            
            
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_TrainingCompleted]            
            
/* =================================================================          
Author  : Ravisha Joshi            
Created On : 02/May/2024          
Description : AdminHeader Training Completed details.          
====================================================================       
-- Change History     
-- No Date  Author  Desc    
-- 1 26 Apr 2025 Ravisha  Comment company condition as data has no companyid = 14 data  
-- ===================================================================  
*/     
--declare  
@PageNo INT = 1,            
@PageSize INT = 10,            
@ActionID INT = 0,            
@StartDate DATETIME = NULL,            
@EndDate DATETIME = NULL,            
@LocationID    VARCHAR(1000) = null,            
@CompanyID INT = 0,            
@ClientID INT = 0,            
@RequirementID INT = 0,           
@DepartmentID   INT   = 0,            
@CostCenterNumber  VARCHAR(100) = NULL,      
@SearchText VARCHAR(150)='""' ,             
@FilterText VARCHAR(250)=NULL ,      
@OrderBy       VARCHAR(50) = 'ClientHiringmanagerID',              
@SortBy        VARCHAR(5)  = 'DESC' ,
@IsFilterable bit = 0
AS            
BEGIN            
 BEGIN TRY            
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;            
  SET NOCOUNT ON;            
  IF @PageSize IS NULL            
  BEGIN            
   SET @PageSize = 10;            
  END;            
  DECLARE @firstRecord INT;            
  SET @firstRecord = (@PageNo - 1) * @PageSize;            
                       
     IF (@SearchText is null)                      
    BEGIN                      
  SET @SearchText='""'                      
    END                     
     DECLARE @PfizerID INT=0    
    select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;  
	    
		
  ;WITH CTE AS (            
            
SELECT CHM.ClientHiringmanagerID,CHM.ClientHiringManagerName as HiringManagers            
  ,CHM.Email as HiringManagerEmails,DM.DepartmentName as HiringManagerDepartments            
  ,ReqLocation.CityName + ', ' + ReqLocation.StateShortName AS HiringManagerLocations,            
  COUNT(HiringManagerTrainingTxnID) AS TrainingCompleted,MAX(HMT.CompletedDate) AS TrainingCompletionDate            
  ,STUFF((SELECT ', ' + REPLACE(TTM.TrainingType ,'&amp;','&') + ' training'            
                            FROM HiringManagerTrainingTxn HMT WITH (NOLOCK)             
                             INNER JOIN TrainingTypeMaster TTM WITH(NOLOCK) ON TTM.TrainingTypeMasterID = HMT.TrainingTypeMasterID            
        WHERE HMT.ClientHiringManagerID = CHM.ClientHiringManagerID AND HMT.HASCOMPLETED=1            
                             ORDER BY TTM.TrainingTypeMasterID             
                             FOR XML PATH('')),             
                            1, 1, '') AS TrainingType            
   from ClientHiringManagerMaster CHM WITH (NOLOCK)            
    INNER JOIN ClientMaster CM with (NOLOCK) ON CM.ClientID = CHM.ClientID            
    INNER JOIN HiringManagerTrainingTxn HMT WITH (NOLOCK) ON HMT.ClientHiringManagerID = CHM.ClientHiringManagerID AND HMT.HASCOMPLETED=1            
    LEFT OUTER JOIN ClientHiringManagerContactTxn catxn  WITH (NOLOCK) ON catxn.ClientHiringManagerID = CHM.ClientHiringManagerID            
    LEFT OUTER JOIN vw_AddressDetail ReqLocation  WITH (NOLOCK)  ON ReqLocation.AddressID= catxn.AddressID            
             LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID=CHM.DepartmentID            
             --LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID            
     WHERE CAST(HMT.CreatedDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, HMT.CreatedDate) AS DATE)             
      AND CAST(ISNULL(@EndDate, HMT.CreatedDate) AS DATE)       
   AND ((@SearchText='""' AND 1=1)                        
      OR (@SearchText<>'""' AND Contains(CHM.ClientHiringManagerName,@SearchText) OR Contains(CHM.Email,@SearchText)))        
   AND  CM.ClientID = @ClientID 
   AND (
        (@IsFilterable = 1 AND ((@PfizerID = @ClientID AND CHM.CompanyID = 14) 
                              OR (@PfizerID <> @ClientID)))
        OR (@IsFilterable = 0 AND CM.CompanyID = @CompanyID)
      )
  AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND DM.DepartmentID = @DepartmentID)            
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))            
        
       AND ((@LocationID IS NOT NULL            
                  AND ReqLocation.StateID IN            
                  (            
     SELECT CAST(Data AS INT)            
                    FROM dbo.Split(@LocationID, ',')            
                  )) OR (@LocationID IS NULL AND 1 = 1))            
      GROUP BY CHM.ClientHiringmanagerID,CHM.ClientHiringManagerName,CHM.Email,DM.DepartmentName,ReqLocation.CityName,ReqLocation.StateShortName            
      )            
            
  SELECT *,COUNT(ClientHiringmanagerID) OVER () TotalCount FROM CTE            
  ORDER BY ClientHiringmanagerID DESC            
  Offset @firstRecord rows            
  Fetch Next @pageSize rows only option (recompile);            
            
  SET NOCOUNT OFF;            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling;            
 END CATCH;            
END;

GO

