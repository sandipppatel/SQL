      
      
                    
                    
CREATE PROCEDURE[dbo].[Usp_SC_GetAll_SupportProviderUserList]                
-- =====================================================                   
-- Author    : Ravisha                    
-- Create date : 11 Oct 2024                    
-- Description : Get All support providers from user master                    
--Parameters : Exec [Usp_SC_GetAll_SupportProviderUserList]                    
-- =====================================================                    
                     
@PageNo              INT          = 1,                    
@PageSize            INT          = 10,                    
@SearchString        VARCHAR(100) = NULL,                    
@OrderBy             VARCHAR(50)  = 'UserEmail',                    
@SortOrder              BIT          = 0, --Asc=0 ,desc=1                      
@IsActive            BIT          = 1,                    
@SupportProviderID   INT          = 0               
AS                    
     BEGIN                    
         BEGIN TRY                    
         SET NOCOUNT ON;                               
                    
  IF(@PageSize = 0)                    
  BEGIN                    
   SELECT @PageSize = COUNT(0)                    
   FROM UserMaster WITH (NOLOCK);                    
  END;                    
        DECLARE @firstRecord INT;                      
        SET @firstRecord = (@pageNo - 1) * @pageSize;                    
                       
  IF (@SupportProviderID > 0)                
  BEGIN                 
  --CREATE TABLE #tempPrimaryContactlist(UserID INT);          
          
  --INSERT INTO #tempPrimaryContactlist          
  --SELECT UserID FROM SupportProviderContactTxn WHERE  SupportProviderID = @SupportProviderID            
            
   SELECT UM.UserID,         
     SPUT.SupportProviderUserTxnID,      
     UM.UserEmail,                    
     LM.LocationName AS OfficeLocation,                    
     UM.RoleID,                    
     UM.IsActive,                    
     UM.DisplayUserName,                    
     UM.CompanyID,                    
     UM.Extension,                    
     RM.RoleName,                    
     PGM.PositionGroupName,                    
     SPM.SupportProviderName AS CompanyName,                    
     cm.CityName,                   
     sm.StateName,                    
     sm.StateShortName,                    
     UM.WorkPhone AS PhoneNumber,                    
     UM.CellPhone,                    
     COUNT(0) OVER() AS TotalCount,                      
     jtm.JobTitleText,                         
	 CASE 
		WHEN ISNULL(CM.CityName, '') = '' AND ISNULL(SM.StateShortName, '') = '' THEN '--'
		WHEN ISNULL(CM.CityName, '') = '' THEN SM.StateShortName
		WHEN ISNULL(SM.StateShortName, '') = '' THEN CM.CityName
		ELSE CM.CityName + ',' + SM.StateShortName
	END AS FullAddress , 
   ISNULL(UAT.StatusID ,1) as StatusID  
  FROM UserMaster UM WITH (NOLOCK)                    
  INNER JOIN RoleMaster RM WITH (NOLOCK) ON RM.RoleID = UM.RoleID                    
  LEFT JOIN LocationMaster LM WITH (NOLOCK) ON LM.LocationID = UM.LocationID                    
  INNER JOIN SupportProviderMaster SPM WITH (NOLOCK) ON SPM.SupportProviderID = UM.SupportProviderID                 
  INNER JOIN SupportProviderUserTxn sput WITH(NOLOCK) ON sput.SupportProviderID = spm.SupportProviderID AND sput.UserID = UM.UserID              
  LEFT JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = UM.CityID                    
  LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = um.StateID                    
  LEFT JOIN CountryMaster CTM WITH (NOLOCK) ON CTM.CountryID = um.CountryID                
  LEFT OUTER JOIN PositionGroupMaster PGM WITH (NOLOCK) ON PGM.PositionGroupMasterID = UM.PositionGroupMasterID                    
  LEFT OUTER JOIN JobTitleMaster jtm WITH (NOLOCK) ON UM.JobTitleID = jtm.JobTitleID                    
  left join UserApprovalTxn UAT WITH (NOLOCK)                        
   on UM.UserID = UAT.UserID         
  WHERE RM.CompanyUserTypeID = 3                
   AND UM.SupportProviderID = @SupportProviderID                
   --AND UM.IsActive = 1                
   --AND UM.UserID NOT IN (Select UserID FROM #tempPrimaryContactlist)            
  ORDER BY CASE                    
    WHEN @OrderBy = 'UserID'                    
    AND @SortOrder = 0                    
    THEN UM.UserID                    
    END ASC,                    
    CASE                    
    WHEN @OrderBy = 'UserID'                    
    AND @SortOrder = 1                    
    THEN UM.UserID                    
    END DESC,                    
    CASE                    
    WHEN @OrderBy = 'UserEmail'                    
    AND @SortOrder = 0                    
    THEN UM.UserEmail                    
  END ASC,                    
    CASE                    
    WHEN @OrderBy = 'UserEmail'                    
    AND @SortOrder = 1                    
    THEN UM.UserEmail                    
    END DESC,                    
    CASE                    
    WHEN @OrderBy = 'RoleName'                    
    AND @SortOrder = 0                    
    THEN RM.RoleName                    
    END ASC,                    
    CASE                    
    WHEN @OrderBy = 'RoleName'                    
    AND @SortOrder = 1                    
    THEN RM.RoleName                    
    END DESC,                    
    CASE                    
    WHEN @OrderBy = 'IsActive'                    
    AND @SortOrder = 1                    
    THEN UM.IsActive                    
    END ASC,                    
    CASE                    
    WHEN @OrderBy = 'IsActive'                    
    AND @SortOrder = 0                    
    THEN UM.IsActive                    
    END DESC,                    
    CASE                    
    WHEN @OrderBy = 'DisplayUserName'                    
    AND @SortOrder = 0                    
    THEN DisplayUserName                    
    END ASC,                    
    CASE                    
    WHEN @OrderBy = 'DisplayUserName'                    
    AND @SortOrder = 1                    
    THEN DisplayUserName                    
    END DESC,                    
    CASE                    
    WHEN @OrderBy = 'Extension'                    
    AND @SortOrder = 0                    
    THEN Extension                    
    END ASC,                    
    CASE                    
    WHEN @OrderBy = 'Extension'                    
    AND @SortOrder = 1                    
    THEN Extension                    
    END DESC,                    
    CASE                    
    WHEN @OrderBy = 'CompanyID'                    
    AND @SortOrder = 0                    
    THEN um.CompanyID                    
    END ASC,                    
    CASE                    
    WHEN @OrderBy = 'CompanyID'                    
    AND @SortOrder = 1                    
    THEN um.CompanyID                    
    END DESC                    
  OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY                    
  OPTION(RECOMPILE);                    
            
  ---DROP TABLE #tempPrimaryContactlist;            
  END;                    
                     
         END TRY                    
         BEGIN CATCH                    
             EXEC dbo.Usperrorhandling;              
    --DROP TABLE #tempPrimaryContactlist;            
         END CATCH;                    
     END;

GO

