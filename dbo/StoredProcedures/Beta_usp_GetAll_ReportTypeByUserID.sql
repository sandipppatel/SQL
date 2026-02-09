CREATE PROCEDURE [Beta_usp_GetAll_ReportTypeByUserID]

/*------------------------------------------------------------
Author		: SWETA RANA 
Updated NO  : 13/12/2019
Description : Retrive the [Beta_usp_GetAll_ReportTypeByUserID] 1,244
-- This was created to display Onboarding,OffBoarding and Compliance Report Type
In rangam cares survey

Dev Roles : 
25 -- OnBoarding
26-OffBoarding
1027-Compliance

Live Role : 
26 -- OnBoarding
27-OffBoarding
39-Compliance
----------------------------------------------------------------*/

@CompanyID TINYINT = NULL,
@UserID    INT     = NULL
AS
     BEGIN
         BEGIN TRY
             SELECT RM.RoleID,
                    UM.UserID,
				RM.RoleName,
				left(RM.RoleName,charindex(' ',RM.RoleName+' ')) as ReportName
             FROM UserMaster UM WITH (NOLOCK)
                  INNER JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = UM.UserID
                  INNER JOIN RoleMaster RM WITH (NOLOCK) ON RM.RoleID = UR.RoleID
			   WHERE UR.UserID = @UserID
                   AND UM.IsActive = 1
			    AND UM.CompanyID=@CompanyID
                   AND RM.RoleID IN(26,25,38) -- OnBoarding,OffBoarding,Compliance
			    ORDER BY RM.RoleName;
			   
			    
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

