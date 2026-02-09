

CREATE PROCEDURE [Usp_Get_IntensityDetailSelection]
	-- =============================================
	-- Author		: Nehal
	-- Create date	: 18-01-2016
	-- Description	: Usp_Get_IntensityDetailSelection
	--Parameters	: Exec [Usp_Get_IntensityDetailSelection] 20598
	-- =============================================
	@IntensityDetailID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT 					
			IDS.ResumeStatus,
			IM.IntensityDescription,
			IDS.IntensityComment,
			RM.RequirementID,
			AccountManager = (select fm.Email from UserCompanyTxn cc
								inner join FromEmailMaster fm on fm.FromEmailID=cc.FromEmailID
								where cc.ClientAccountTypeID=1 and cc.UserID= RUT.AccountManager),
			ResourceCoordinator = (select fm.Email from UserCompanyTxn cc
								inner join FromEmailMaster fm on fm.FromEmailID=cc.FromEmailID
								where cc.ClientAccountTypeID=1 and cc.UserID= RUT.ResourceCoordinator),
			TeamLead = (select fm.Email from UserCompanyTxn cc
								inner join FromEmailMaster fm on fm.FromEmailID=cc.FromEmailID
								where cc.ClientAccountTypeID=1 and cc.UserID = RUT.TeamLead),
			STUFF((SELECT ';' + email 
					FROM FromEmailMaster 
					WHERE userid in(SELECT userid 
										FROM RequirementAssignTxn 
										WHERE RequirementID = rm.RequirementID 
												and IsRequirementAssignedActive=1)
				FOR XML PATH(''), TYPE)
				.value('.','NVARCHAR(MAX)'),1,1,' ') as 'AssignUserEmail',
			NULLIF(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),'') AS CandidateName,
			RM.RequirementCode,
			UM1.DisplayUserName As 'CommentBy',
			STUFF((	SELECT distinct ';'+fm.Email 
					from CandidateCallConversationTxn cctx
						inner join CallConversation ccc on ccc.CallConversationID=cctx.CallConversationID
						inner join UserCompanyTxn cc on cc.UserID=cctx.UserID
						inner join FromEmailMaster fm on fm.FromEmailID=cc.FromEmailID
						where RequirementID=rm.RequirementID and CandidateID=Cm.CandidateID
						and IsDefaultLogin=1 and cc.ClientAccountTypeID=1
						and TemplateID=18
				FOR XML PATH(''), TYPE)
			.value('.','NVARCHAR(MAX)'),1,1,' ') as ConversationUserEmail
		FROM IntensityDetailSelection IDS WITH (NOLOCK)
			LEFT OUTER JOIN IntensityMaster IM WITH (NOLOCK) ON IDS.IntensityMasterID = IM.IntensityMasterID
			LEFT OUTER JOIN Selection S WITH (NOLOCK) ON IDS.SelectionID = S.SelectionID
			LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON s.RequirementID = RM.RequirementID			
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RM.RequirementID = RUT.RequirementID
			LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID	
			--LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = IDS.UserID
			LEFT OUTER JOIN UserMaster UM1 WITH (NOLOCK) ON IDS.CommentBy = UM1.UserID 			
		WHERE IntensityDetailID = @IntensityDetailID			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

