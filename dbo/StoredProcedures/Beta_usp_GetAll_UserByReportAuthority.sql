

CREATE PROCEDURE [Beta_usp_GetAll_UserByReportAuthority]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 12-09-2019
	-- Description	: Get All user by Report Authority
	--Parameters	: Exec [Beta_usp_GetAll_UserByReportAuthority] 234
	-- =============================================
	@UserID INT = 0
	,@RoleBase INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;;

				
			
		 IF @RoleBase=1-- user filter for incentive report TR and SA user
			BEGIN
				IF EXISTS (SELECT TOP 1 RoleID FROM UserRoles WITH(NOLOCK) WHERE RoleID in(1,5,6,17) --check login user is admin,HR,OM roles then all TR and SA user other report
					AND UserID=@UserID)	
					BEGIN
						SELECT * FROM UserMaster UM WITH(NOLOCK)
						INNER JOIN (SELECT UserID FROM UserRoles UR WITH(NOLOCK) 
								WHERE UR.RoleID in (10,30,31,36,8,13,34,35,14,37)
								GROUP BY UR.UserID
						)roles ON roles.UserID=UM.UserID
						WHERE UM.IsActive=1
					END
				ELSE
					BEGIN
						WITH q
							AS (
								SELECT *
								FROM UserReportAuthority WITH(NOLOCK)
									WHERE ParentUserID = @UserID -- this condition defines the ultimate ancestors in your chain, change it as appropriate
								UNION ALL
								SELECT m.*
								FROM UserReportAuthority m WITH(NOLOCK)
								JOIN q ON m.ParentUserID = q.UserID
							)
							SELECT m.UserID
								,um.DisplayUserName,roleID
							FROM (
								SELECT q.UserID
								FROM q			
								UNION			
								SELECT @UserID
								) m
							INNER JOIN UserMaster um WITH(NOLOCK) 
									ON um.UserID = m.UserID 
							INNER JOIN (SELECT UserID,Count(0)as cnt FROM UserRoles UR WITH(NOLOCK) 
								WHERE UR.RoleID in (10,30,31,36,8,13,34,35,14,37)
								GROUP BY UR.UserID							
							)roles ON roles.UserID=UM.UserID
							WHERE um.IsActive = 1
					END
			END
		ELSE IF @RoleBase=2 --get the list of user for GPM filter
			BEGIN
				SELECT um.UserID,um.DisplayUserName
				FROM UserMaster UM WITH(NOLOCK)
				INNER JOIN UserRoles UR WITH(NOLOCK)
					ON UR.UserID=UM.UserID
				WHERE um.IsActive = 1
				AND UR.RoleID IN(14,13)
			END
		ELSE IF @RoleBase=3 --get the list of user for GPM filter
			BEGIN
				DECLARE @Roles VARCHAR(500)
				SELECT @Roles=keyvalue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ClubDashboard.Role' AND CompanyID=1

				SELECT um.UserID,um.DisplayUserName
				FROM UserMaster UM WITH(NOLOCK)				
				WHERE um.RoleID IN(select Data FROM DBO.Split(@Roles,','))
				ORDER BY Um.DisplayUserName ASC
			END

		IF @RoleBase=0 
			BEGIN
				WITH q
				AS (
					SELECT *
					FROM UserReportAuthority WITH(NOLOCK)
						WHERE ParentUserID = @UserID -- this condition defines the ultimate ancestors in your chain, change it as appropriate
					UNION ALL
					SELECT m.*
					FROM UserReportAuthority m WITH(NOLOCK)
					JOIN q ON m.ParentUserID = q.UserID
				)
				SELECT m.UserID
					,um.DisplayUserName
				FROM (
					SELECT q.UserID
					FROM q			
					UNION			
					SELECT @UserID
					) m
				INNER JOIN UserMaster um WITH(NOLOCK) ON um.UserID = m.UserID
				WHERE um.IsActive = 1
			END
		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

