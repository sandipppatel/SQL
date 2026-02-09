

CREATE PROCEDURE [dbo].[Beta_usp_GetAll_UserOn_Submission]   
/*    
Author  : Haresh     
Updated NO  : 03/10/2017    
Description : Retrive the [Beta_usp_GetAll_UserByRole]    
----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.      UpdatedDate              UpdatedBy                  Description
1.         07-May-2025           	Ravisha                    Commented condition for ClientAccountTypeID and added @CompanyID
2.         08-Aug-2025           	Sunil Jadhav              Added distinct to avoid duplication 

----------------------------------------------------------------------------------------------------
*/
 @CompanyID TINYINT=NULL  
 ,@ClientAccountTypeID INT=NULL  
 ,@UserID INT=NULL  
   
AS  
BEGIN  
 BEGIN TRY  
  
 Declare @UserRoleID INT=0  
 select @UserRoleID=RoleID from UserMaster where UserID=@UserID  
   
 IF @ClientAccountTypeID=0  
  BEGIN  
   SET @ClientAccountTypeID=NULL  
  END  
   
   
select * from(  
 SELECT DISTINCT UM.UserID,DisplayUserName +' - '+ RM.RoleName as DisplayUserName  
  ,Rno=case when rm.RoleID in(8,35,36) then 1  
  when rm.RoleID in(14,13) then 2   
  when rm.RoleID in(2,33,34) then 3  
  when rm.RoleID in(10,31,31,37) then 4  
  when rm.RoleID=6 then 5  
  when rm.RoleID=16 then 6  
  when rm.RoleID=28 then 7  
  end  
  FROM UserMaster UM WITH (NOLOCK)   
   INNER JOIN UserCompanyTxn uct WITH (NOLOCK)   
    ON um.UserID=uct.UserID   
   INNER JOIN RoleMaster RM WITH (NOLOCK)   
    ON RM.RoleID=UM.RoleID  
  WHERE uct.CompanyID= @CompanyID  
 --  AND uct.ClientAccountTypeID=ISNULL(1,uct.ClientAccountTypeID)  
   AND um.IsActive=1  
   AND uct.IsActive=1  
   AND um.RoleID in(2,33,34,6,8,35,36,10,31,31,37,14,13,16,28)  
   ) f  
    
  ORDER BY rno ,DisplayUserName ASC  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

