
    
CREATE PROCEDURE[usp_SC_GetAll_UserMaster]    
 -- =============================================    
 -- Author  : Haresh Kyada    
 -- Create date : 28 OCT 2024   
 -- Description : Get All Record of dbo.UserMaster    
 -- Parameters : Exec [usp_SC_GetAll_UserMaster] 1,0,'vish','UserEmail',0,0,1    
 -- =============================================    
 @PageNo INT = 1    
 ,@PageSize INT = 0    
 ,@SearchString VARCHAR(100) = NULL    
 ,@OrderBy VARCHAR(50) = 'UserEmail'    
 ,@SortBy BIT = 0 --Asc=0 ,desc=1    
 ,@RoleID INT = 0    
 ,@IsActive BIT = NULL 
 ,@CompanyUserTypeID INT =0
 ,@ClientID INT=0
 ,@SupportProviderID INT=0
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  IF (@SearchString is null or @SearchString = '')    
      BEGIN    
		SET @SearchString ='""'    
      END    
    
    
  IF (@PageSize = 0)    
	BEGIN    
		SELECT @PageSize = Count(0)    
		FROM UserMaster WITH (NOLOCK)    
	END    
      
    
  DECLARE @firstRecord INT    
    
  SET @firstRecord = (@pageNo - 1) * @pageSize    
    
  SELECT UM.UserID    
     ,UM.UserEmail    
     ,LM.LocationName as OfficeLocation    
     ,UM.RoleID    
     ,UM.IsActive    
     ,UM.DisplayUserName    
     ,UM.CompanyID    
     ,UM.Extension    
     ,RM.RoleName    
     ,CM.CompanyName    
	 ,RemoteAccess=CASE WHEN UM.IsRemote=1 THEN 'Yes' ELSE 'No' END  
     ,LockedAccount=CASE WHEN UCI.IsLocked=1 THEN 'Locked' ELSE NULL END    
     ,COUNT(0) OVER () AS TotalCount         
  FROM UserMaster UM WITH (NOLOCK)    
   INNER JOIN RoleMaster RM WITH (NOLOCK) ON RM.RoleID=UM.RoleID    
   INNER JOIN LocationMaster LM WITH(NOLOCK) ON LM.LocationID = UM.LocationID    
   INNER JOIN CompanyMaster CM WITH(NOLOCK) ON cm.CompanyID=um.CompanyID      
   LEFT join UserLockInformation UCI WITH(NOLOCK) ON UCI.UserID=um.UserID 
   LEFT join ClientUserTxn CUT WITH(NOLOCK) ON CUT.UserID=um.UserID 
   LEFT join SupportProviderUserTxn SPUT WITH(NOLOCK) ON SPUT.UserID=um.UserID 
   WHERE ((@RoleID<>0 and um.RoleID=@RoleID) OR (@RoleID=0 and 1=1))    
	AND    
	((@IsActive is not null and um.IsActive=@IsActive) OR (@IsActive is null and 1=1))    
	AND(((@SearchString <> '""') AND (CONTAINS((UserEmail,Extension,DisplayUserName,WorkPhone), @SearchString)    
     OR(um.DisplayUserName like '%'+@SearchString+'%' )))    
	OR ((@SearchString = '""')AND (1 = 1))) 
	AND ((@CompanyUserTypeID<>0 and RM.CompanyUserTypeID=@CompanyUserTypeID) OR (@CompanyUserTypeID=0 and 1=1))  
	AND ((@ClientID<>0 and CUT.ClientID=@ClientID) OR (@ClientID=0 and 1=1))  
	AND ((@SupportProviderID<>0 and SPUT.SupportProviderID=@SupportProviderID) OR (@SupportProviderID=0 and 1=1))  
  ORDER BY CASE     
    WHEN @OrderBy = 'UserID'    
     AND @SortBy = 0    
     THEN UM.UserID    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'UserID'    
     AND @SortBy = 1    
     THEN UM.UserID    
    END DESC    
   ,CASE     
    WHEN @OrderBy = 'UserEmail'    
     AND @SortBy = 0    
     THEN UM.UserEmail    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'UserEmail'    
     AND @SortBy = 1    
     THEN UM.UserEmail    
    END DESC    
   ,CASE     
    WHEN @OrderBy = 'RoleName'    
     AND @SortBy = 0    
     THEN RM.RoleName    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'RoleName'    
     AND @SortBy = 1    
     THEN RM.RoleName    
    END DESC    
   ,CASE     
    WHEN @OrderBy = 'IsActive'    
     AND @SortBy = 1    
     THEN UM.IsActive    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'IsActive'    
     AND @SortBy = 0    
     THEN UM.IsActive    
    END DESC       
   ,CASE     
    WHEN @OrderBy = 'DisplayUserName'    
     AND @SortBy = 0    
     THEN DisplayUserName    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'DisplayUserName'    
     AND @SortBy = 1    
     THEN DisplayUserName    
    END DESC    
   ,CASE     
    WHEN @OrderBy = 'Extension'    
     AND @SortBy = 0    
     THEN Extension    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'Extension'    
     AND @SortBy = 1    
     THEN Extension    
    END DESC    
   ,CASE     
    WHEN @OrderBy = 'CompanyID'    
     AND @SortBy = 0    
     THEN um.CompanyID    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'CompanyID'    
     AND @SortBy = 1    
     THEN um.CompanyID    
    END DESC       
    Offset @firstRecord rows    
    
  FETCH NEXT @pageSize rows ONLY    
  OPTION (RECOMPILE);    
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling     END CATCH;    
END

GO

