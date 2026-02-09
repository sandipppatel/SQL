
CREATE PROCEDURE [Beta_usp_Report_UserLogDetails]
/*
Author: Shailesh Desai
Created On : 14-12-2020
Parameters : Exec Beta_usp_Report_UserLogDetails   1,20,'01/01/2020','03/31/2020',0,1
DECLARE 
*/
@PageNo INT = 1
,@PageSize INT = 20
,@StartDate DATETIME =   NULL ---'2017-06-05'
,@EndDate DATETIME =  NULL --- '2017-06-10'
,@UserID INT = 0
,@CompanyID TINYINT=0

 AS
BEGIN
	BEGIN TRY		
		
		declare @cnt int = 1, @firstRecord int = 0
		SET @firstRecord = (@pageNo - 1) * @pageSize  
		
		IF (@UserID IS NULL OR @UserID = '' OR @UserID = 0)
			BEGIN
				SET	@UserID = 0;
			END
				
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = GETDATE();
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END

			;WITH CTE AS
			(
			SELECT 
				PR.PermissionDescription AS Permission,TL.DMLAction,TL.ActionDate,UMFROM.DisplayUserName AS AccessGivenBy,UMTO.DisplayUserName AS UserName
				 from TableLog TL WITH(NOLOCK)
				INNER JOIN UserMaster UMFROM WITH(NOLOCK) ON UMFROM.UserID = TL.UserID
				INNER JOIN UserMaster UMTO WITH(NOLOCK) ON UMTO.UserID = TL.RecordID
				INNER JOIN Permission PR WITH(NOLOCK) ON PR.PermissionID = TL.ExistingID
				WHERE CHARINDEX('Permission',TL.DMLAction) > 1 
						AND TL.RecordID  = @UserID	
						AND CAST(ActionDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate	 AS DATE)		

				UNION

				SELECT
				RM.RoleName AS Permission,TL.DMLAction,TL.ActionDate,UMFROM.DisplayUserName AS AccessGivenBy,UMTO.DisplayUserName AS UserName
				 from TableLog TL WITH(NOLOCK)
				INNER JOIN UserMaster UMFROM WITH(NOLOCK) ON UMFROM.UserID = TL.UserID
				INNER JOIN UserMaster UMTO WITH(NOLOCK) ON UMTO.UserID = TL.RecordID
				INNER JOIN RoleMaster RM WITH(NOLOCK) ON RM.RoleID = TL.ExistingID
				WHERE CHARINDEX('Permission',TL.TableName) <= 0 
						AND TL.RecordID  = @UserID		
						AND CAST(ActionDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate	 AS DATE)		
				UNION

				SELECT
				TL.TableName AS Permission,TL.DMLAction,TL.ActionDate,UMFROM.DisplayUserName AS AccessGivenBy,UMTO.DisplayUserName AS UserName
				 from TableLog TL WITH(NOLOCK)
				INNER JOIN UserMaster UMFROM WITH(NOLOCK) ON UMFROM.UserID = TL.UserID
				INNER JOIN UserMaster UMTO WITH(NOLOCK) ON UMTO.UserID = TL.RecordID
				WHERE CHARINDEX('RemoteUserLogin',TL.TableName) >= 1 
					AND TL.RecordID  = @UserID
					AND CAST(ActionDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate	 AS DATE)		
				)

				SELECT *
					,COUNT(0) OVER() AS TotalCount  
				FROM CTE
				ORDER BY ActionDate DESC
		 
				OFFSET @firstRecord Rows
				Fetch NEXT @PageSize Rows Only Option (recompile);
		
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

