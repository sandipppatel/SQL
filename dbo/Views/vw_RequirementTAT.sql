




CREATE VIEW [dbo].[vw_RequirementTAT]
as
Select rm.RequirementID, 
	rm.RequirementCode
	,Um.UserID 
	,um.DisplayUserName	 
	,RequirementTAT=DateDiff(mi, rat.CreatedDate,isnull((Select top 1 CandidateCallConversationDate from CandidateCallConversationTxn cc  WITH(NOLOCK)
						  where cc.RequirementID=rm.RequirementID and CC.UserID=RAT.UserID and CC.UserID = Um.UserID order by CandidateCallConversationDate ),rat.CreatedDate))

	,rat.CreatedDate
from 
RequirementAssignTxn rat WITH(NOLOCK)
inner join RequirementMaster rm WITH(NOLOCK) ON rm.RequirementID=rat.RequirementID
inner join UserMaster um WITH(NOLOCK) ON um.UserID=rat.UserID and RoleID=8--TR

GO

