  
  
CREATE PROCEDURE [dbo].[Beta_usp_Get_RequirementAssignUser]  
 -- =============================================  
 -- Author  : Shailesh Desai  
 -- Create date : 04/09/2020  
 -- Description : Get the requirement Assign user  
 --Parameters : Exec [Beta_usp_Get_RequirementAssignUser]   
 -- =============================================  
 --  SrNo Updated Date  Updated By    Desc  
 -- 1  22 DEC 2023   Shailesh Desai   Added Condition When User is Unassigned from requirement not showing in list.  
 -- 2  20 May 2025   Shailesh Desai   CAb 11566 
   
 @RequirementID INT = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  select RAT.RequirementID     
   ,Concat(ISNULL(UM.DisplayUserName,'-'),CASE WHEN RAT.IsPrimary = 1 THEN ' - Primary' ELSE ' - Secondary' END) as UserName     
    from RequirementAssignTxn RAT with(nolock)  
   left join UserMaster UM with(nolock) on RAT.UserID=UM.UserID  
   left join Rolemaster rrM with(nolock) on rrM.RoleID=UM.RoleID 
   Where RAT.RequirementID=@RequirementID AND IsRequirementAssignedActive = 1  and rrM.CompanyUserTypeID = 1
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

