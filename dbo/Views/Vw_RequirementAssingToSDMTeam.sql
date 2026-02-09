CREATE VIEW [dbo].[Vw_RequirementAssingToSDMTeam]
AS 
Select RequirementID,
RAT.UserID,UMT2.DisplayUserName,
RequirementAssignDate
,( Select top 1			CASE When UMT.RoleID in (6,11,12,28,30) THEN UMT.DisplayUserName 
	When UMTSDM.RoleID in (6,11,12,28,30) THEN UMTSDM.DisplayUserName 
	When UMTSDM1.RoleID in (6,11,12,28,30) THEN UMTSDM1.DisplayUserName  END SDM 
from RequirementAssignTxn UM WITH(NOLOCK)
	LEFT JOIN UserReportAuthority UR WITH (NOLOCK) ON UR.UserID = UM.UserID
	LEFT JOIN Usermaster UMT WITH (NOLOCK) ON UMT.UserID = UR.ParentUserID 

	LEFT JOIN UserReportAuthority URSDM WITH (NOLOCK) ON URSDM.UserID = UMT.UserID
	LEFT JOIN Usermaster UMTSDM WITH (NOLOCK) ON UMTSDM.UserID = URSDM.ParentUserID

	LEFT JOIN UserReportAuthority URSDM1 WITH (NOLOCK) ON URSDM1.UserID = UMTSDM.UserID
	LEFT JOIN Usermaster UMTSDM1 WITH (NOLOCK) ON UMTSDM1.UserID = URSDM1.ParentUserID
	Where UM.UserID = RAT.UserID and (UMT.RoleID in (6,11,12,28,30) OR UMTSDM.RoleID in (6,11,12,28,30) OR UMTSDM1.RoleID in (6,11,12,28,30))
)SDM
 FROM RequirementAssignTxn RAT WITH(NOLOCK)
	LEFT JOIN Usermaster UMT2 WITH (NOLOCK) ON UMT2.UserID = RAT.UserID 
 Where  -- CAST(RequirementAssignDate as DATE) >= CAST('2021-08-01' as date ) --  And CAST('2021-08-07' as date )
 IsRequirementAssignedActive = 1

GO

