CREATE PROCEDURE [usp_GetAll_UserByReportAuthority]
	-- =============================================
	-- Author		: Nikita
	-- Create date	: 11-04-2016
	-- Description	: Get All user by Report Authority
	--Parameters	: Exec [Usp_GetAll_UserByReportAuthority] 234
	-- =============================================
	@UserID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;;

		WITH q
		AS (
			SELECT *
			FROM UserReportAuthority
			WHERE ParentUserID = @UserID -- this condition defines the ultimate ancestors in your chain, change it as appropriate
			
			UNION ALL
			
			SELECT m.*
			FROM UserReportAuthority m
			JOIN q ON m.ParentUserID = q.UserID
			)
		--SELECT q.UserID,um.DisplayUserName
		--FROM q
		--inner join UserMaster um on um.UserID=q.UserID
		--where um.IsActive=1
		SELECT m.UserID
			,um.DisplayUserName
		FROM (
			SELECT q.UserID
			FROM q			
			UNION			
			SELECT @UserID
			) m
		INNER JOIN UserMaster um ON um.UserID = m.UserID
		WHERE um.IsActive = 1

		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END
--GO


--ALTER PROCEDURE [dbo].[usp_GetAll_UserByReportAuthority]
--	-- =============================================
--	-- Author		: Nikita
--	-- Create date	: 11-04-2016
--	-- Description	: Get All user by Report Authority
--	--Parameters	: Exec [Usp_GetAll_UserByReportAuthority] 234
--	-- =============================================
--	@UserID INT = 0
--	,@FlagID bit=0--Flag for 0-getting descendant OM->AM->TL->TR
--				  --Flag for 1-getting ancestor TR->TL->AM->OM
--AS
--BEGIN
--	BEGIN TRY
--		SET NOCOUNT ON;
--		if(@FlagID=0)
--		begin
--			;WITH q
--			AS (
--				SELECT *
--				FROM UserReportAuthority
--				WHERE ParentUserID = @UserID -- this condition defines the ultimate ancestors in your chain, change it as appropriate
				
--				UNION ALL
				
--				SELECT m.*
--				FROM UserReportAuthority m
--				JOIN q ON m.ParentUserID = q.UserID
--				)
--			--SELECT q.UserID,um.DisplayUserName
--			--FROM q
--			--inner join UserMaster um on um.UserID=q.UserID
--			--where um.IsActive=1
--			SELECT m.UserID
--				,um.DisplayUserName
--				,um.UserEmail
--			FROM (
--				SELECT q.UserID
--				FROM q			
--				UNION			
--				SELECT @UserID
--				) m
--			INNER JOIN UserMaster um ON um.UserID = m.UserID
--			WHERE um.IsActive = 1
--		end

--		else
--			begin
--				;WITH q
--					AS (
--						SELECT *
--						FROM UserReportAuthority
--						WHERE  UserID= @UserID 
						
--						UNION ALL
						
--						SELECT m.*
--						FROM UserReportAuthority m
--						JOIN q ON m.UserID = q.ParentUserID ---- this condition defines the ultimate ancestors in your chain, change it as appropriate
--						)		
--					SELECT m.UserID
--						,um.DisplayUserName
--						,um.UserEmail
--					FROM (
--						SELECT q.UserID
--						FROM q			
--						UNION			
--						SELECT @UserID
--						) m
--					INNER JOIN UserMaster um ON um.UserID = m.UserID
--					WHERE um.IsActive = 1
--			end

--		SET NOCOUNT OFF;
--	END TRY

--	BEGIN CATCH
--		EXEC dbo.uspErrorHandling
--	END CATCH;
--END
--GO

GO

