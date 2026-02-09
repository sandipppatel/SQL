

CREATE PROCEDURE [Beta_usp_Get_SmartUserRankOnRequirement]
/*
	Author		:	Haresh
	Created ON.	:	15-Oct-2019
	Description :	Check is smart user record Get SmartUserRankOnRequirement
	EXEC Beta_usp_Get_SmartUserRankOnRequirement 1,14,162457
*/
@CompanyID TINYINT=0
,@RoleID INT =0
,@ClientAccountID INT=0
,@RequirementID INT
AS

BEGIN
  BEGIN TRY
	SET NOCOUNT ON
			
SELECT DISTINCT UM.UserID,UM.DisplayUserName,RM.RoleName,ISNULL(SR.SmartRank,1000) as Rank,SR.Score
			,(SELECT COUNT(RST.UserID)
				FROM RequirementAssignTxn rst  WITH(NOLOCK) WHERE RequirementAssignDate>= DATEADD(HOUR,-24,GETDATE()) AND  UserID=UM.UserID )AS LastDay 
			FROM UserMaster UM WITH(NOLOCK)
				INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
					ON uct.UserID=um.UserID
				INNER JOIN RoleMaster RM WITH(NOLOCK) 
					ON  rm.RoleID=UM.RoleID
				LEFT JOIN	
				( select ROW_NUMBER() OVER(Partition by SR1.UserID Order by Sr1.SmartRank ASC) SRNo, 
				 SR1.UserID, SR1.RequirementID, SR1.SmartRank, SR1.Score  from  SmartUserRankOnRequirement SR1 WITH(NOLOCK) Where SR1.RequirementID=@RequirementID ) AS SR
					ON SR.UserID=UM.UserID  and SR.SRNo =1
			WHERE um.isactive=1  
				AND uct.IsActive=1
				AND um.userID in (select UserID FROM  UserRoles UR WITH(NOLOCK)
					WHERE UR.RoleID IN (8,14,35,36,13)--Role In ( TL and TR)
					)
				AND uct.CompanyID=@CompanyID
				AND uct.ClientAccountTypeID=@ClientAccountID 
				
				Order by Rank ASC
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

