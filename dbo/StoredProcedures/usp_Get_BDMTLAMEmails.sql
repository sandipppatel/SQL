
CREATE PROCEDURE [usp_Get_BDMTLAMEmails] 
/*
Author		:	Nehal T
Created ON.	:	09/14/2017
Description :	Get BDM, TL, AM emails along with secondary/supplementary emails based on requirement
Parameter	:	exec [usp_Get_BDMTLAMEmails] @RequirementID = 33684  
*/
 @RequirementID INT = 0 
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
				;WITH USEREMAIL AS (SELECT 
				STUFF((SELECT ';' + um.useremail FROM usermaster um LEFT JOIN RequirementSecondaryUserTxn RSUT1 WITH (NOLOCK) ON  um.userid = RSUT1.TeamLeadID
								WHERE RSUT1.RequirementID = RM.RequirementID
										FOR XML path('')),1,1,'') AS SecondaryTL
				,STUFF((SELECT ';' + um.useremail FROM usermaster um LEFT JOIN RequirementSecondaryUserTxn RSUT1 WITH (NOLOCK) ON  um.userid = RSUT1.AccountManagerID
								WHERE RSUT1.RequirementID = RM.RequirementID
										FOR XML path('')),1,1,'') AS SecondaryAM
	
				,(SELECT useremail FROM usermaster WITH (NOLOCK) WHERE userid = CH.BusinessDevelopmentManagerID) AS BDM
				,(SELECT useremail FROM usermaster WITH (NOLOCK) WHERE userid = RUT.TeamLead) AS TL
				,(SELECT useremail FROM usermaster WITH (NOLOCK) WHERE userid = RUT.AccountManager) AS AM	
				from RequirementMaster RM with(nolock)
					INNER JOIN ClientMaster CM ON CM.ClientID = RM.ClientID
						LEFT JOIN ClientHolding CH ON CH.ClientID = CM.ClientID
					LEFT JOIN RequirementUserTxn RUT ON RUT.RequirementID = RM.RequirementID
			where RM.RequirementID=@RequirementID
			)

			SELECT BDM,AM, TL,(CASE WHEN BDM IS NULL THEN '' ELSE BDM + ';' END) + 
			(CASE WHEN AM IS NULL THEN '' ELSE AM + ';' END) +
			(CASE WHEN TL IS NULL THEN '' ELSE TL +';' END)+
			(CASE WHEN SecondaryAM IS NULL THEN '' ELSE SecondaryAM +';' END) +
			(CASE WHEN SecondaryTL IS NULL THEN '' ELSE SecondaryTL +';' END) 
			 AS Email
			FROM userEmail  WITH (NOLOCK) 

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

