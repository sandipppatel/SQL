CREATE PROCEDURE [Beta_Usp_Career_GetRequirementContactPerson]
	
/*
Author		:	vaibhavi
Created ON.	:	15-March-2019
Description :	Get Requirement Contact Person (TeamLead)
Parameter	:	exec [Beta_Usp_Career_GetRequirementContactPerson]
				@RequirementID = 1
*/

@RequirementID INT = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT rm.RequirementID,
                    rm.RequirementCode,
                    rutxn.AccountManager,
                    ISNULL(rutxn.TeamLead,rutxn.SDMID)as TeamLead,
                    TL.DisplayUserName AS TeamLeadName,
                    AM.DisplayUserName AS AccountManagerName,
                    fm.Email AS TeamLeadEmail,
                    am.UserEmail AS AccountManagerEmail,
                    Phone = '908-704-8843',
                    tl.Extension,
                    RecruiterEmail = STUFF(
                                          (
                                              SELECT+';'+FEM.Email
                                              FROM UserMaster UM WITH (NOLOCK)
                                                   INNER JOIN UserCompanyTxn UCT WITH (NOLOCK) ON UCT.UserID = UM.UserID
                                                   INNER JOIN FromEmailMaster FEM WITH (NOLOCK) ON fem.FromEmailID = Uct.FromEmailID
                                                                                                   AND FEM.ClientAccountTypeID = 1
                                                   INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON rat.UserID = um.UserID
                                                                                                        AND rat.IsRequirementAssignedActive = 1
                                              WHERE um.IsActive = 1
                                                    AND RAT.RequirementID = rm.RequirementID
                                                    AND um.RoleID = 8
                                              FOR XML PATH('')
                                          ), 1, 1, '')
             FROM RequirementMaster rm WITH (NOLOCK)
                  LEFT JOIN ClientMaster cM WITH (NOLOCK) ON cM.ClientID = rm.ClientID
                  LEFT JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = rm.RequirementID
                  LEFT JOIN UserMaster TL WITH (NOLOCK) ON tl.UserID =ISNULL(rutxn.TeamLead,rutxn.SDMID)
                  LEFT JOIN UserMaster AM WITH (NOLOCK) ON am.UserID = rutxn.AccountManager
                  LEFT JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = tl.UserID
                                                                AND uct.ClientAccountTypeID = 1
                  LEFT JOIN FromEmailMaster fm WITH (NOLOCK) ON fm.FromEmailID = uct.FromEmailID
             WHERE rm.RequirementID = @RequirementID;
		   SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

