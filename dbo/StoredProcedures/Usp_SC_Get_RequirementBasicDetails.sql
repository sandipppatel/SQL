  
CREATE PROCEDURE [dbo].[Usp_SC_Get_RequirementBasicDetails]  
   
/*  
Author  : Aravindhan  
Created ON. : 21-Jun-2022  
Description : Get Requirement basic  Details  
      
Parameter : exec Usp_SC_Get_RequirementBasicDetails @RequirementID = 3648  
------------------------------------------------------------------------------------------------  
-- Change History   
-- No		Date			Author				Desc  
-- 1		2 June 2025		Brijesh		       CAB 11710
*/  
  
@RequirementID INT = NULL  
AS  
BEGIN  
 BEGIN TRY  
     SET NOCOUNT ON;  
       
   SELECT   
		rm.RequirementID,  
		rm.RequirementCode,  
		rm.RequirementJobDescription,  
		jtm.JobTitleText,  
		zm.ZIPCode,  
		ctm.CityName,  
		stm.StateShortName,  
		RM.ClientID,  
		UM.UserEmail AccountManagerEmail 
		,AllEmails = UM.UserEmail
   FROM RequirementMaster rm WITH (NOLOCK)  
       INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID  
       INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID  
       LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID  
       LEFT JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID  
       LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID  
       LEFT JOIN CityMaster ctm WITH (NOLOCK) ON ctm.CityID = zm.CityID  
       LEFT JOIN StateMaster stm WITH (NOLOCK) ON stm.StateID = ctm.StateID  
       LEFT JOIN CountryMaster cttm WITH (NOLOCK) ON stm.CountryID = cttm.CountryID  
	   LEFT JOIN RequirementAssignTxn RUT ON RUT.RequirementID = Rm.RequirementID 
	   AND RUT.IsPrimary = 1 AND RUT.IsRequirementAssignedActive=1
	   LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RUT.UserID   
	
	--LEFT JOIN(
	--SELECT RM.RequirementID,
 --   AllEmails = UM.UserEmail
 --       LTRIM(RTRIM(
 --           ISNULL(
 --               CASE         
 --                   WHEN TL.UserID IS NOT NULL THEN fm.Email         
 --                   WHEN RCM.UserID IS NOT NULL THEN RCMEmail.Email         
 --                   ELSE SDMEmail.Email         
 --               END, ''
 --           ) + 
 --           CASE 
 --               WHEN EXISTS (
 --                   SELECT 1
 --                   FROM UserMaster UM 
 --                   INNER JOIN RequirementAssignTxn RAT ON RAT.UserID = UM.UserID
 --                   WHERE UM.IsActive = 1 AND RAT.RequirementID = rm.RequirementID AND UM.RoleID IN (8, 35, 36)
 --               )
 --               THEN ';' + 
 --                   ISNULL((
 --                       SELECT 
 --                           STUFF((
 --                               SELECT ';' + DistinctEmails.Email
 --                               FROM (
 --                                   SELECT DISTINCT FEM.Email
 --                                   FROM UserMaster UM WITH (NOLOCK)
 --                                   INNER JOIN UserCompanyTxn UCT WITH (NOLOCK) ON UCT.UserID = UM.UserID
 --                                   INNER JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.FromEmailID = UCT.FromEmailID
 --                                   INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.UserID = UM.UserID AND RAT.IsRequirementAssignedActive = 1
 --                                   WHERE UM.IsActive = 1 
 --                                     AND RAT.RequirementID = rm.RequirementID 
 --                                     AND UM.RoleID IN (8, 35, 36)
	--								  AND UCT.CompanyID=RM.CompanyID
 --                               ) AS DistinctEmails
 --                               FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
 --                   ), '')
 --               ELSE ''
 --           END
 --       ))
	--	FROM RequirementMaster rm WITH (NOLOCK)        
	--	LEFT JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = rm.RequirementID        
	--	LEFT JOIN UserMaster TL WITH (NOLOCK) ON TL.UserID = rutxn.TeamLead  
	--	LEFT JOIN UserMaster SDM WITH (NOLOCK) ON SDM.UserID = rutxn.SDMID        
	--	LEFT JOIN UserMaster RCM WITH (NOLOCK) ON RCM.UserID = rutxn.RecruitingManager
	--	-- Emails for TL, RCM, SDM
	--	LEFT JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = TL.UserID AND uct.CompanyID = RM.CompanyID
	--	LEFT JOIN FromEmailMaster fm WITH (NOLOCK) ON fm.FromEmailID = uct.FromEmailID        
	--	LEFT JOIN UserCompanyTxn RCMuct WITH (NOLOCK) ON RCMuct.UserID = RCM.UserID AND RCMuct.ClientAccountTypeID = 1        
	--	LEFT JOIN FromEmailMaster RCMEmail WITH (NOLOCK) ON RCMEmail.FromEmailID = RCMuct.FromEmailID        
	--	LEFT JOIN UserCompanyTxn SDMuct WITH (NOLOCK) ON SDMuct.UserID = SDM.UserID AND SDMuct.ClientAccountTypeID = 1        
	--	LEFT JOIN FromEmailMaster SDMEmail WITH (NOLOCK) ON SDMEmail.FromEmailID = SDMuct.FromEmailID        

	--	WHERE rm.RequirementID = @RequirementID
	--) users ON users.RequirementID=RM.RequirementID
   WHERE rm.RequirementID = @RequirementID;   
      
     RETURN @RequirementID;   
 END TRY  
 BEGIN CATCH  
     EXEC uspErrorHandling;  
 END CATCH;  
END;

GO

