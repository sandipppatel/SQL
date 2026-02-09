
CREATE PROCEDURE [Usp_Service_RequirementPriorityList]
/*
	Author:Haresh 
	Created On : 29-08-2015
	Decription : Return the Requirment Priority List...
	Parameters : Exec [Usp_Service_RequirementPriorityList] 
-------------------------------------------------------------------------------------------------------------
Changed History

Srno	Updated on		Updated By					Desc
1		19-Apr-2024		Sandip Patel				Priority Wise data not displaying.
*/
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		
				SELECT ROW_NUMBER() OVER (
						ORDER BY RM.RequirementID ASC
						)as 'Rank'
					,RM.RequirementCode 
					,CONVERT(VARCHAR(15), RPSD.PriorityDateFrom, 101) AS PriorityDate
					,isnull(STUFF((
							SELECT ',' + SearchString
							FROM RequirementSearchString RSS  WITH(NOLOCK)
							WHERE RSS.RequirementID = RM.RequirementID
							FOR XML PATH('')
								,TYPE
							).value('.', 'NVARCHAR(MAX)'), 1, 1, ''),'') AS Keywords
					,isnull(STUFF((
							SELECT ',' + DisplayUserName
							FROM UserMaster UM  WITH(NOLOCK)
							INNER JOIN RequirementAssignTxn RAT  WITH(NOLOCK) ON RAT.UserID = UM.UserID
							WHERE RAT.RequirementID = RM.RequirementID
							FOR XML PATH('')
								,TYPE
							).value('.', 'NVARCHAR(MAX)'), 1, 1, ''),'') AS 'TRName'
					
				FROM RequirementMaster RM  WITH(NOLOCK)
				INNER JOIN RequirementPriorityStartDate RPSD WITH(NOLOCK) ON RPSD.RequirementID = RM.RequirementID
				WHERE RPSD.IsPriority = 1 and CAST(getdate() as date) between  CAST(PriorityDateFrom as date) 
						and  CAST(ISNULL(PriorityDateTo,dateadd(day,+7,PriorityDateFrom)) as date) 
				AND RM.ClientID<>110 Order by PriorityDateFrom desc
		--	END
			
		--END
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

