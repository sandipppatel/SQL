CREATE PROCEDURE [dbo].[Beta_usp_GetAll_UserByRole_IncludeAssignedInActive]  
/*  
Author  : Sweta Rana  
Updated NO  : 2021-12-08  
Description : Get all the users also include inactive if they are assigned to any req   
--exec Beta_usp_GetAll_UserByRole_IncludeAssignedInActive 14,14,7,1341,53605  
Chnages History  
--Auther  Date  Desc  
--Haresh Kyada 11/09/2024 remove ClientAccountTypeID=1 where condition  
*/  
 @CompanyID TINYINT=NULL  
 ,@RoleID INT=NULL  
 ,@ClientAccountTypeID INT=NULL  
 ,@UserID INT=NULL  
 ,@RequirementID INT=0  
   
AS  
BEGIN  
 BEGIN TRY  
  
 IF @RoleID=0  
  BEGIN  
   SET @RoleID=NULL  
  END  
   
  Declare @UserRoleID INT=0  
  select @UserRoleID=RoleID from UserMaster WITH (NOLOCK)  where UserID=@UserID;  
  
  IF @UserRoleID not in (8,35,36,10,31,32,37,14,13)--not in SA,Recruiter and TL then all user  
   BEGIN  
    SET @ClientAccountTypeID=NULL  
   END  
  
  IF @ClientAccountTypeID=0  
   BEGIN  
    SET @ClientAccountTypeID=NULL  
   END  
   SET @ClientAccountTypeID=CASE WHEN @CompanyID=1 then 1 when @CompanyID=14 then 4 END

   ;WITH CTE AS (  
    SELECT DISTINCT UM.UserID  
      ,DisplayUserName  
      ,UM.RoleID,RM.RoleName  
      ,Uct.ClientAccountTypeID  
      ,um.IsActive as Useractive  
      ,uct.IsActive as UserCompanyActive  
      ,IsAssigned = (SELECT TOP 1 1 FROM RequirementUsertxn RUT WITH(NOLOCK)   
        WHERE ((@RequirementID>0 AND RUT.RequirementID=@RequirementID )OR(@RequirementID=0 AND 1=1))  
        AND (UM.UserID = RUT.TeamLead OR UM.UserID  = RUT.SDMID))  
      FROM UserMaster UM WITH (NOLOCK)  
      INNER JOIN UserCompanyTxn uct WITH (NOLOCK)  
       ON um.UserID=uct.UserID  
      INNER JOIN RoleMaster RM WITH (NOLOCK)  
       ON RM.RoleID=UM.RoleID  
      WHERE uct.CompanyID= @CompanyID  
       AND UCT.ClientAccountTypeID=@ClientAccountTypeID
	   AND (((@RoleID = 2) AND (UM.RoleID IN (2,21,29,33,34) OR  UM.userID=444)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager  
          OR ((@RoleID = 11) AND UM.RoleID IN (11,12,28,30))--Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery  
       OR ((@RoleID = 14) AND UM.RoleID IN (13,14)) -- Team Leader,Assistance Team Lead  
       OR ((@RoleID = 10) AND UM.RoleID IN (10,31,32,37)) --Search Associate,Sr. Search Associate,Jr. Search Associate,Search Associate Team Lead  
          OR ((@RoleID=8) AND UM.RoleID in (8,35,36))--Recruiter,Sr. Recruiter,Jr. Recruiter  
       OR ((@RoleID NOT IN(2,14,11) AND @roleID<>23 AND UM.RoleID = ISNULL(@RoleID,UM.RoleID)))  
       OR ( @RoleID IN (23) AND (UM.RoleID=23 OR UM.UserID IN(1568,334)))  
       OR ( @RoleID in (24,26,27) AND UM.UserID IN (SELECT UserID From UserRoles WHERE RoleID=@RoleID))--Business development Manager  
   ))  
  
   SELECT * FROM CTE cte  
   WHERE --ClientAccountTypeID=1 AND -- based on TA ATS this is not required and in Sourcepros run as per compnayID not used of client account  
   ((cte.Useractive=0 AND cte.UserCompanyActive=0 AND IsAssigned > 0)  
      OR  
     ( cte.Useractive=1 AND cte.UserCompanyActive=1))  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

