
CREATE PROCEDURE [Beta_usp_GetAll_UserForRangamCaresKPI]
/*
Author		: Sweta  
Updated NO  : 12/12/2019
Description : Retrive the [Beta_usp_GetAll_UserForRangamCaresKPI] 1,1027

-- LIve Roles :
	--5 - HR Manager
	--17 - HR
	--26-OnBoarding
	--27 - OffBoarding
	--39 -- Compliance

	-- Dev :
	--5 - HR Manager
	--17 - HR
	--25-OnBoarding
	--26 - OffBoarding
	--1027-Compliance
*/
	@CompanyID TINYINT=NULL,
	@ReportTypeID INT=NULL
	
AS
BEGIN
	BEGIN TRY
	DECLARE @OnboardingRole INT = 0
	DECLARE @OffboardingRole INT = 0
	DECLARE @ComplianceRole INT = 0
	DECLARE @HRManager INT = 0
	DECLARE @HR INT = 0

	Select @ComplianceRole = RoleID   from RoleMaster WITH(NOLOCK) WHERE RoleName ='Compliance'
	Select @OnboardingRole =  RoleID   from RoleMaster WITH(NOLOCK) WHERE RoleName ='OnBoarding Executive'
	Select @OffboardingRole =  RoleID   from RoleMaster WITH(NOLOCK) WHERE RoleName ='OffBording Executive' 
	Select @HRManager =  RoleID   from RoleMaster WITH(NOLOCK) WHERE RoleName ='HR Manager'
	Select @HR =  RoleID   from RoleMaster WITH(NOLOCK) WHERE RoleName ='HR'
	   


	SELECT DISTINCT 
		UM.UserID,DisplayUserName 
		FROM UserMaster UM WITH (NOLOCK) 
			INNER JOIN UserCompanyTxn uct WITH (NOLOCK) 
				ON um.UserID=uct.UserID 
			INNER JOIN UserRoles UR WITH (NOLOCK) 
				ON ur.UserID=um.UserID
			INNER JOIN RoleMaster RM WITH (NOLOCK) 
				ON RM.RoleID=UR.RoleID
		WHERE uct.CompanyID= @CompanyID
			AND um.IsActive=1
			AND uct.IsActive=1
			AND ( (@ReportTypeID=@OnboardingRole AND ((UR.RoleID=@OnboardingRole) OR 

			(UR.RoleID = @OnboardingRole
					    AND -- ONBOARDING ROLES
                               EXISTS
                         (
                             SELECT 1
                             FROM UserRoles WITH (NOLOCK)
                             WHERE UserID = UM.UserID
                                   AND (RoleID = @HRManager
                                        OR RoleID = @HR)
                         ))))
				OR 
				(@ReportTypeID=@OffboardingRole AND ((UR.RoleID=@OffboardingRole) OR 

			(UR.RoleID = @OffboardingRole
					    AND -- ONBOARDING ROLES
                               EXISTS
                         (
                             SELECT 1
                             FROM UserRoles WITH (NOLOCK)
                             WHERE UserID = UM.UserID
                                   AND (RoleID = @HRManager
                                        OR RoleID = @HR)
                         ))))
					OR
					(@ReportTypeID=@ComplianceRole AND ((UR.RoleID=@ComplianceRole) OR 

			(UR.RoleID = @ComplianceRole
					    AND -- ONBOARDING ROLES
                               EXISTS
                         (
                             SELECT 1
                             FROM UserRoles WITH (NOLOCK)
                             WHERE UserID = UM.UserID
                                   AND (RoleID = @HRManager
                                        OR RoleID = @HR)
                         )))))

					GROUP BY UM.DisplayUserName,
                                  Um.UserID,
						    UR.RoleID,
						    RM.RoleName 
		ORDER BY DisplayUserName ASC






			--AND ((UR.RoleID=26) OR (UR.RoleID = 25
			--		    AND -- ONBOARDING ROLES
   --                            EXISTS
   --                      (
   --                          SELECT 1
   --                          FROM UserRoles WITH (NOLOCK)
   --                          WHERE UserID = UM.UserID
   --                                AND (RoleID = 5
   --                                     OR RoleID = 17)
   --                      )  AND @ReportTypeID=25)-- HR OR HR Manager Role
			--		OR (UR.RoleID = 26 -- OFFBOARDING ROLES
			--		    AND 
   --                            EXISTS
   --                      (
   --                          SELECT 1
   --                          FROM UserRoles WITH (NOLOCK)
   --                          WHERE UserID = UM.UserID
   --                                AND (RoleID = 5
   --                                     OR RoleID = 17)
   --                      ) AND  @ReportTypeID=26)
			--		OR (UR.RoleID = 1027
			--		    AND -- COMPLIANCE ROLES
   --                            EXISTS
   --                      (
   --                          SELECT 1
   --                          FROM UserRoles WITH (NOLOCK)
   --                          WHERE UserID = UM.UserID
   --                                AND (RoleID = 5
   --                                     OR RoleID = 17)
   --                      ) AND ReportTy ))
					    
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

