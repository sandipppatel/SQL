

    
       
               
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_TrainingAndSupport]               
--===========================================================              
--Author  : Ravisha              
--Updated On : 16/May/2024              
--Description : Get detail of Admin Header...TrainingAndSupport              
--===========================================================              
--DECLARE                   
@LocationID    VARCHAR(500) = '0',              
@StartDate     DATETIME     = NULL,              
@EndDate       DATETIME     = NULL,              
@CompanyID     INT          = 0,              
@ClientID      INT          = 0,        
@RequirementID INT = 0,        
@DepartmentID  INT = 0        
AS              
     BEGIN              
         BEGIN TRY              
             SET NOCOUNT ON;              
             SET @EndDate = DATEADD(ms, 86399997, @EndDate);              
                          
             IF @LocationID = 'null'              
                OR @LocationID = '0'              
                OR @LocationID = ''              
                OR @LocationID = '1'              
                 BEGIN              
                     SET @LocationID = NULL;              
                 END;              
            
    DECLARE @PfizerID INT=0    
    select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;  
	    
    DECLARE @TrainingCompleted INT = 0,              
    @SupportVolunteers INT = 0;              
                  
   ;WITH CTE1 AS (              
 SELECT DISTINCT CHM.ClientHiringmanagerID              
  FROM ClientHiringManagerMaster CHM WITH (NOLOCK)              
    INNER JOIN ClientMaster CM with (NOLOCK) ON CM.ClientID = CHM.ClientID              
             INNER JOIN HiringManagerTrainingTxn HMT WITH (NOLOCK) ON HMT.ClientHiringManagerID = CHM.ClientHiringManagerID AND HMT.HASCOMPLETED=1              
             --INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHM.ClientHiringManagerID              
             --INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = RHMT.RequirementID              
             --LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID              
    LEFT OUTER JOIN ClientHiringManagerContactTxn catxn  WITH (NOLOCK) ON catxn.ClientHiringManagerID = CHM.ClientHiringManagerID              
    LEFT OUTER JOIN vw_SC_AddressDetail ReqLocation  WITH (NOLOCK)  ON ReqLocation.AddressID= catxn.AddressID              
             LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID=CHM.DepartmentID              
                WHERE CAST(HMT.CreatedDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, HMT.CreatedDate) AS DATE)               
      AND CAST(ISNULL(@EndDate, HMT.CreatedDate) AS DATE)   
	  AND ((@PfizerID=@ClientID AND CHM.CompanyID = 14) OR (@PfizerID<>@ClientID AND 1=1))              
                  AND (((@ClientID is not null and @ClientID <> 0  ) and CM.ClientID = @ClientID ) OR              
      ((@ClientID is null or @ClientID = 0)  and 1=1)) AND ((@LocationID IS NOT NULL              
    AND ReqLocation.CityID IN ( SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))) OR (@LocationID IS NULL AND 1 = 1))              
      GROUP BY CHM.ClientHiringmanagerID --,CHM.ClientHiringManagerName,CHM.Email,DM.DepartmentName,ReqLocation.CityName,ReqLocation.StateShortName              
      )              
              
  SELECT @TrainingCompleted = (SELECT DISTINCT COUNT(ClientHiringmanagerID) OVER () TotalCount FROM CTE1);              
              
             --END TRAINING              
     ---START SUPPORT VOLUNTEER              
              
      SELECT @SupportVolunteers =  COUNT(DISTINCT CMM.CommunityMemberID)              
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
  AND C.IsActive = 1 AND CST.ClientStatusMasterId = 2 AND CAST(CMM.RegisteredDate AS DATE) BETWEEN CAST(ISNULL(@StartDate,CMM.RegisteredDate) AS DATE)               
  AND CAST(ISNULL(@EndDate, CMM.RegisteredDate) AS DATE)     
  	  AND ((@PfizerID=@ClientID AND C.CompanyID = 14) OR (@PfizerID<>@ClientID AND 1=1)) AND
   (((@ClientID is not null and @ClientID <> 0 ) and C.ClientID = @ClientID ) OR ((@ClientID is null or @ClientID = 0) and 1=1))               
   AND ((@LocationID IS NOT NULL AND CML.StateID IN ( SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))) OR (@LocationID IS NULL AND 1 = 1))              
              
            
    select ISNULL(@TrainingCompleted,0) AS TrainingCompleted,              
      ISNULL(@SupportVolunteers,0) AS SupportVolunteers              
              
     SET NOCOUNT OFF;              
         END TRY              
         BEGIN CATCH              
             EXEC uspErrorHandling;              
         END CATCH;              
     END;

GO

