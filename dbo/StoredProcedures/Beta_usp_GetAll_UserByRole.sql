CREATE PROCEDURE [Beta_usp_GetAll_UserByRole]  
/*  
Author  : Haresh   
Updated NO  : 03/10/2017  
Description : Retrive the [Beta_usp_GetAll_UserByRole]  
  
Updated by sweta -- 14 Nov 2022  
Added Role 43 Associate Director – Service Delivery when Role ID =11  
  
--Updated by Sweta -- 30 Nov 2022  
Added UserID =444(Sunil)to display under SDM -- Request from Bhavin  
  
--Updated by Shailesh -- 12 July 2023  
Added UserID =1479(Bhavin)to display under DSD -- Request from Bhavin  
*/  
--EXEC Beta_usp_GetAll_UserByRole 14,13,7,1341
--DECLARE  
 @CompanyID TINYINT=NULL  
 ,@RoleID INT=0  
 ,@ClientAccountTypeID INT=0  
 ,@UserID INT=NULL  
   
AS  
BEGIN  
 BEGIN TRY  
  
 DECLARE @Role_DirectorofFulfillmentandClientEngagement INT = 0  
 SELECT @Role_DirectorofFulfillmentandClientEngagement = CONVERT(INT, KeyValue)  from AppConfig WITH(NOLOCK) where KeyText='Role.DirectorFulfillment' and CompanyID = 1  
  
 --IF @RoleID=0  
 -- BEGIN  
 --  SET @RoleID=NULL  
 -- END  
   
 Declare @UserRoleID INT=0  
 select @UserRoleID=RoleID from UserMaster WITH (NOLOCK)  where UserID=@UserID  
 IF @UserRoleID not in (8,35,36,10,31,32,37,14,13)--not in SA,Recruiter and TL then all user  
  BEGIN  
   SET @ClientAccountTypeID=NULL  
  END  
  
 IF @ClientAccountTypeID=0  
  BEGIN  
   SET @ClientAccountTypeID=NULL  
  END  
   
 SELECT DISTINCT UM.UserID,DisplayUserName,UM.RoleID,RM.RoleName   
  FROM UserMaster UM WITH (NOLOCK)   
   INNER JOIN UserCompanyTxn uct WITH (NOLOCK)   
    ON um.UserID=uct.UserID      
   INNER JOIN RoleMaster RM WITH (NOLOCK)   
    ON RM.RoleID=UM.RoleID  
  WHERE uct.CompanyID= @CompanyID  
   AND (((@RoleID = 2) AND (UM.RoleID IN (2,21,29,33,34) OR  UM.userID=444 )) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager  
   OR ((@RoleID = 11) AND (UM.RoleID IN (11,12,28,30,43) OR UM.UserID=444))--Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery --Sweta rana -- 30 Nov -- Add Sunil as SDM for BMS request from Bhavin  
   OR ((@RoleID = 14) AND UM.RoleID IN (13,14)) -- Team Leader,Assistance Team Lead  
   OR ((@RoleID = 13) AND UM.UserID IN (SELECT UserID From UserRoles WHERE RoleID=@RoleID))-- Assistance Team Lead  
   OR ((@RoleID = 10) AND UM.RoleID IN (10,31,32,37)) --Search Associate,Sr. Search Associate,Jr. Search Associate,Search Associate Team Lead  
   OR ((@RoleID=8) AND UM.RoleID in (8,35,36))--Recruiter,Sr. Recruiter,Jr. Recruiter  
   OR ((@RoleID NOT IN(2,14,11) AND @roleID<>23 AND UM.RoleID =ISNULL(@RoleID,UM.RoleID)))  
   OR ((@RoleID IN(23) AND ( Um.RoleID =@RoleID AND UM.RoleID=@RoleID)  
   OR ( @RoleID IN(23) AND (UM.RoleID=23 OR UM.UserID IN(1568,334)))))  
   OR ((@RoleID=24) AND UM.UserID IN (SELECT UserID From UserRoles WHERE RoleID=@RoleID))--Business development Manager  
   OR ((@RoleID=26) AND UM.UserID IN (SELECT UserID From UserRoles WHERE RoleID=@RoleID))  
   OR ((@RoleID=27) AND UM.UserID IN (SELECT UserID From UserRoles WHERE RoleID=@RoleID))  
   OR ((@RoleID=30) AND (UM.RoleID = 30 OR UM.UserID IN(1479)))
   OR  ((@RoleID=0) AND UM.RoleID in (8,35,36,2,21,29,33,34,11,12,28,30,43,30,10,31,32,37,13,14,2,21,29,33,34))
   OR ((@RoleID=@Role_DirectorofFulfillmentandClientEngagement) AND UM.UserID IN (SELECT UserID From UserRoles WHERE RoleID=@RoleID))  
   )  
   --AND UR.RoleID =ISNULL(@RoleID,Ur.RoleID)  
   AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)  
   AND um.IsActive=1  
   AND uct.IsActive=1  
  ORDER BY DisplayUserName ASC  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

