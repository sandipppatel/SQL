
CREATE PROCEDURE [Usp_Report_User_Hierarchy_Stucture] 

/*
Author		 :	Shailesh Desai
Created Date	 :	17/05/2018
Description	 :	User Hierarchy Report Chart
Parameter		 :	Exec [Usp_Report_User_Hierarchy_Stucture]  @PageNo  = 1, @UserId = 25

*/

@PageNo INT = 1,
@UserID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             IF(@UserID > 0)
                 BEGIN
				 
					DECLARE @USERtbl TABLE (USERIDS INT)
					IF EXISTS(SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE RoleID = 2 AND UserID = @UserID )
						  BEGIN		  
							Declare @USERParentIDtbl TABLE (USERParentIDS INT)
							 INSERT INTO @USERParentIDtbl
								SELECT @UserID
								UNION ALL
								SELECT URA.UserID 
								FROM UserMaster U WITH(NOLOCK) INNER JOIN 
								UserReportAuthority URA WITH(NOLOCK) ON U.USERID = URA.UserID
								INNER JOIN UserMaster UM WITH(NOLOCK) ON URA.ParentUserID = UM.UserID 
								WHERE URA.ParentUserID = @UserID AND UM.IsActive = 1
				
							INSERT INTO @USERtbl
								SELECT @UserID
								UNION ALL
								SELECT URA.UserID 
									FROM UserMaster U WITH(NOLOCK) INNER JOIN 
									   UserReportAuthority URA WITH(NOLOCK) ON U.USERID = URA.UserID
									   INNER JOIN UserMaster UM WITH(NOLOCK) ON URA.ParentUserID = UM.UserID 
									   WHERE URA.ParentUserID IN(SELECT UPS.USERParentIDS FROM @USERParentIDtbl UPS)
									   AND UM.IsActive = 1	
									   
							INSERT INTO @USERtbl
								SELECT @UserID
								UNION ALL
								SELECT URA.UserID 
									FROM UserMaster U WITH(NOLOCK) INNER JOIN 
									   UserReportAuthority URA WITH(NOLOCK) ON U.USERID = URA.UserID
									   INNER JOIN UserMaster UM WITH(NOLOCK) ON URA.ParentUserID = UM.UserID 
									   WHERE URA.ParentUserID IN(SELECT UT.USERIDS FROM @USERtbl UT)
									   AND UM.IsActive = 1	
						  END 					   
					ELSE
						  BEGIN
							INSERT INTO @USERtbl
							Select @UserID
							UNION
							SELECT URA.USERID 
							FROM UserMaster U WITH(NOLOCK) INNER JOIN 
							UserReportAuthority URA WITH(NOLOCK) ON U.USERID = URA.UserID
							INNER JOIN UserMaster UM WITH(NOLOCK) ON URA.ParentUserID = UM.UserID 
							WHERE URA.ParentUserID = @UserID
							AND UM.IsActive = 1
						  END
						  

					

                     SELECT --UM.UserID,
                     UM.DisplayUserName [UserName],
                     RM.RoleName,
                     --RM.RoleID,
                     --UR.ParentUserID,
                     UMP.DisplayUserName [ReportTo]
                     FROM UserMaster UM
                          LEFT JOIN UserReportAuthority UR WITH (NOLOCK) ON UM.UserID = UR.UserID
                          LEFT JOIN UserMaster UMP WITH (NOLOCK) ON UR.ParentUserID = UMP.UserID
                          JOIN RoleMaster RM ON UM.RoleID = RM.RoleID
                     WHERE UM.IsActive = 1
                           AND UM.RoleID NOT IN(15, 19, 21)
                           AND UM.UserID NOT IN(94,1363,13,20,146,278,339,422,1064,1078,1081,1260,1339,1340,1341,1362,1402)
                     AND ((@UserID IS NULL
                           OR @UserID = '')
                          AND 1 = 1
                          OR @UserID IS NOT NULL
                          AND @UserID <> ''
                          AND UR.ParentUserID IN(SELECT US.USERIDS FROM @USERtbl US))
                     ORDER BY UM.DisplayUserName ASC;
                 END;
             ELSE
                 BEGIN
                     SELECT --UM.UserID,
                     UM.DisplayUserName [UserName],
                     RM.RoleName,
                     --RM.RoleID,
                     --UR.ParentUserID,
                     UMP.DisplayUserName [ReportTo]
                     FROM UserMaster UM
                          LEFT JOIN UserReportAuthority UR WITH (NOLOCK) ON UM.UserID = UR.UserID
                          LEFT JOIN UserMaster UMP WITH (NOLOCK) ON UR.ParentUserID = UMP.UserID
                          JOIN RoleMaster RM ON UM.RoleID = RM.RoleID
                     WHERE UM.IsActive = 1
                           AND UM.RoleID NOT IN(9, 15, 19, 21)
                           AND UM.UserID NOT IN(94,1363,13,20,146,278,339,422,1064,1078,1081,1260,1339,1340,1341,1362,1402,57,55,31,147)
                     ORDER BY UM.DisplayUserName ASC;
                 END;

	 --SELECT TL.DisplayUserName [UserName]						
		--				,rpt.DisplayUserName AS [ReportTo]						
		--				,RL.RoleName
		--				FROM UserMaster AM WITH(NOLOCK)
		--					INNER JOIN UserReportAuthority ReportTO WITH(NOLOCK)
		--						ON ReportTO.ParentUserID=AM.UserID
		
		--					INNER JOIN UserReportAuthority TLLevel WITH(NOLOCK)
		--						ON TLLevel.ParentUserID=ReportTO.UserID

		--					INNER JOIN UserMaster RPT WITH(NOLOCK) 
		--						ON RPT.UserID=ReportTO.UserID

		--					INNER JOIN UserMaster TL WITH(NOLOCK) 
		--						ON TL.UserID=TLLevel.UserID

		--					INNER JOIN RoleMaster RL WITH(NOLOCK) 
		--						ON RL.RoleID = TL.RoleID
		--					WHERE TL.IsActive=1 
		--							AND TL.RoleID NOT IN(15, 19, 21) 
		--							AND  ReportTO.ParentUserID NOT IN (2)
		--							AND ((@UserID IS NULL
		--							   OR @UserID = '')
		--							  AND 1 = 1
		--							  OR @UserID IS NOT NULL
		--							  AND @UserID <> '')
		--				UNION ALL 
		--					SELECT
		--						um.DisplayUserName [UserName]								
		--						,ReportTo.DisplayUserName as [ReportTo]								
		--						,RL.RoleName AS RoleName								
		--						 FROM USERMASTER um 
		--							INNER JOIN UserReportAuthority URP
		--								ON URP.UserID=UM.UserID
		--									AND URP.ParentUserID = 12
		--							INNER JOIN USERMASTER ReportTo on ReportTo.UserID=urp.ParentUserID
		--							INNER JOIN RoleMaster RL WITH(NOLOCK) 
		--						ON RL.RoleID = UM.RoleID where um.IsActive=1 
		--							AND UM.RoleID NOT IN(15, 19, 21) 
		--							AND URP.ParentUserID NOT IN (2)
		--							AND ((@UserID IS NULL
		--							   OR @UserID = '')
		--							  AND 1 = 1
		--							  OR @UserID IS NOT NULL
		--							  AND @UserID <> '')
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF(@@ERROR <> 0)
                 BEGIN
                     EXEC uspErrorHandling;
                 END;
         END CATCH;
     END;

GO

