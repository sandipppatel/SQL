
CREATE PROCEDURE [Usp_CareerPage_Requirement_ContactPerson]
	/*
Author		:	Haresh
Created ON.	:	03-August-2016
Description :	Get Requirement Contact Person (TeamLead ) and when apply then send notification on this 
Parameter	:	exec [Usp_CareerPage_Requirement_ContactPerson]
				@RequirementID = 1
Updated : Added Recuiter Email for Notification Mail when apply from career site
*/
	@RequirementID INT = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

	SELECT rm.RequirementID
			,rm.RequirementCode
			,rutxn.AccountManager
			,rutxn.TeamLead
			,TL.DisplayUserName as TeamLeadName
			,AM.DisplayUserName as AccountManagerName
			,fm.Email as TeamLeadEmail	
			,am.UserEmail as AccountManagerEmail
			,Phone='908-704-8843'
			,tl.Extension
			,RecruiterEmail=STUFF((
						SELECT +';' + FEM.Email
						FROM UserMaster UM WITH (NOLOCK)
						inner join UserCompanyTxn UCT WITH(NOLOCK) 
							on UCT.UserID=UM.UserID
						inner join FromEmailMaster FEM WITH(NOLOCK) 
							on fem.FromEmailID=Uct.FromEmailID and FEM.ClientAccountTypeID=1
						inner join RequirementAssignTxn RAT WITH (NOLOCK)
							on rat.UserID=um.UserID and rat.IsRequirementAssignedActive=1
						Where um.IsActive=1 and RAT.RequirementID=rm.RequirementID and um.RoleID=8
						FOR XML Path('')
						), 1, 1, '')
		FROM RequirementMaster rm WITH (NOLOCK)
		LEFT JOIN ClientMaster cM WITH (NOLOCK) on cM.ClientID=rm.ClientID
		LEFT JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = rm.RequirementID
		LEFT JOIN UserMaster TL WITH (NOLOCK) on tl.UserID=rutxn.TeamLead
		LEFT JOIN UserMaster AM WITH (NOLOCK) on am.UserID=rutxn.AccountManager
		LEFT JOIN UserCompanyTxn uct WITH (NOLOCK) on uct.UserID=tl.UserID and uct.ClientAccountTypeID=1
		left join FromEmailMaster fm  WITH (NOLOCK) on fm.FromEmailID=uct.FromEmailID
		WHERE rm.RequirementID= @RequirementID

		
		
		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

