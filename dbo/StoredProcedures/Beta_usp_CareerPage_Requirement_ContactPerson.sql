           
CREATE PROCEDURE [Beta_usp_CareerPage_Requirement_ContactPerson]            
 /*            
Author  : Haresh            
Created ON. : 03-August-2016            
Description : Get Requirement Contact Person (TeamLead ) and when apply then send notification on this             
Parameter : exec [Beta_usp_CareerPage_Requirement_ContactPerson] 124523        
    @RequirementID = 1            
Updated : Added Recuiter Email for Notification Mail when apply from career site            
*/            
/*            
----------------------------------------------------------------------------------------------------            
Update History :-            
----------------------------------------------------------------------------------------------------            
SrNo.     UpdatedDate     UpdatedBy           Description            
1.        15 Dec 2023     Shailesh Desai      CAB ID 10130 - Added SDM email insted of AM on 15 Dec 2023            
2.        24 Jun 2024     Shailesh Desai      Adding Requirement Assign User List          
3.        16 Sep 2024     Brijesh   CAb 10670         
*/          
--declare      
 @RequirementID INT =0    
AS            
BEGIN            
 BEGIN TRY            
  SET NOCOUNT ON            
            
 SELECT       
    rm.RequirementID,            
    rm.RequirementCode,            
    rutxn.AccountManager,            
    -- Priority: TeamLead > RM > SDM      
    CASE       
        WHEN TL.UserID IS NOT NULL THEN TL.UserID       
        WHEN RCM.UserID IS NOT NULL THEN RCM.UserID       
        ELSE SDM.UserID       
    END AS TeamLead,        
    CASE       
        WHEN TL.UserID IS NOT NULL THEN TL.DisplayUserName       
        WHEN RCM.UserID IS NOT NULL THEN RCM.DisplayUserName       
        ELSE SDM.DisplayUserName       
    END AS TeamLeadName,      
    CASE       
        WHEN TL.UserID IS NOT NULL THEN fm.Email       
        WHEN RCM.UserID IS NOT NULL THEN RCMEmail.Email       
        ELSE SDMEmail.Email       
    END AS TeamLeadEmail,          
    CASE    
    WHEN TL.UserID IS NOT NULL THEN COALESCE(NULLIF(TL.WorkPhone, ''), NULLIF(TL.CellPhone, ''))    
    WHEN RCM.UserID IS NOT NULL THEN COALESCE(NULLIF(RCM.WorkPhone , ''), NULLIF(RCM.CellPhone, ''))    
    ELSE COALESCE(NULLIF(SDM.WorkPhone , ''), NULLIF(SDM.CellPhone, ''))    
 END AS Phone,      
    CASE       
       WHEN TL.UserID IS NOT NULL THEN TL.Extension       
        WHEN RCM.UserID IS NOT NULL THEN RCM.Extension       
        ELSE SDM.Extension       
    END AS Extension,      
    -- Recruiter Details      
    RecruiterName = STUFF((      
        SELECT ';' + UM.DisplayUserName      
        FROM UserMaster UM WITH (NOLOCK)      
        INNER JOIN UserCompanyTxn UCT WITH(NOLOCK) ON UCT.UserID = UM.UserID      
        INNER JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID = UCT.FromEmailID AND FEM.ClientAccountTypeID = 1      
        INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.UserID = UM.UserID AND RAT.IsRequirementAssignedActive = 1      
        WHERE UM.IsActive = 1 AND RAT.RequirementID = rm.RequirementID AND UM.RoleID IN (8, 35, 36)      
        FOR XML PATH('')), 1, 1, ''),      
    RecruiterEmail = STUFF((      
        SELECT ';' + FEM.Email      
        FROM UserMaster UM WITH (NOLOCK)      
        INNER JOIN UserCompanyTxn UCT WITH (NOLOCK) ON UCT.UserID = UM.UserID      
        INNER JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.FromEmailID = UCT.FromEmailID AND FEM.ClientAccountTypeID = 1      
        INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.UserID = UM.UserID AND RAT.IsRequirementAssignedActive = 1      
        WHERE UM.IsActive = 1 AND RAT.RequirementID = rm.RequirementID AND UM.RoleID IN (8, 35, 36)      
        FOR XML PATH('')), 1, 1, '')      
 FROM RequirementMaster rm WITH (NOLOCK)      
 LEFT JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = rm.ClientID      
 LEFT JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = rm.RequirementID      
 LEFT JOIN UserMaster TL WITH (NOLOCK) ON TL.UserID = rutxn.TeamLead
 LEFT JOIN UserMaster SDM WITH (NOLOCK) ON SDM.UserID = rutxn.SDMID  -- Service Delivery Manager      
 LEFT JOIN UserMaster RCM WITH (NOLOCK) ON RCM.UserID = rutxn.RecruitingManager  -- Recruitment Manager      
       
 -- Fetch emails for TL, RM, and SDM      
 LEFT JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = TL.UserID AND uct.ClientAccountTypeID = 1      
 LEFT JOIN FromEmailMaster fm WITH (NOLOCK) ON fm.FromEmailID = uct.FromEmailID      
 LEFT JOIN UserCompanyTxn RCMuct WITH (NOLOCK) ON RCMuct.UserID = RCM.UserID AND RCMuct.ClientAccountTypeID = 1      
 LEFT JOIN FromEmailMaster RCMEmail WITH (NOLOCK) ON RCMEmail.FromEmailID = RCMuct.FromEmailID      
 LEFT JOIN UserCompanyTxn SDMuct WITH (NOLOCK) ON SDMuct.UserID = SDM.UserID AND SDMuct.ClientAccountTypeID = 1      
 LEFT JOIN FromEmailMaster SDMEmail WITH (NOLOCK) ON SDMEmail.FromEmailID = SDMuct.FromEmailID      
 WHERE rm.RequirementID = @RequirementID;      
      
            
   SELECT TOP 2       
     UM.UserID,  
     UM.DisplayUserName,           
     FEM.Email,         
  COALESCE(NULLIF(UM.WorkPhone, ''), NULLIF(UM.CellPhone, ''), '908-704-8843') AS Phone,         
     case when COALESCE(NULLIF(UM.WorkPhone, ''), NULLIF(UM.CellPhone, '')) is not null then UM.Extension else '' end as Extension    
  FROM UserMaster UM WITH (NOLOCK)            
  INNER JOIN UserCompanyTxn UCT WITH (NOLOCK) ON UCT.UserID = UM.UserID            
  INNER JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.FromEmailID = UCT.FromEmailID AND FEM.ClientAccountTypeID = 1            
  INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.UserID = UM.UserID AND RAT.IsRequirementAssignedActive = 1            
  WHERE UM.IsActive = 1           
  AND RAT.RequirementID = @RequirementID           
  AND UM.RoleID IN (8, 35, 36)            
  ORDER BY RAT.IsPrimary DESC;      
        
 END TRY            
            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

