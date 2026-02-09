CREATE PROCEDURE[dbo].[Beta_Usp_SPBoard_Filters]     
/*    
 Author  : Nehal.    
 Created On : 05/28/2021    
 Description : Get Requirement ID's based on SP Board Filters...    
 Parameters :     
 Exec [Beta_Usp_SPBoard_Filters] @CompanyID = 1, @ClientAccountTypeID = 0,@LogInUserID = 1078,@ClubID = 1 ,@StartDate = '2022-05-01', @EndDate = '2022-05-28' 96816, 96590, 96835    
 --Do not consider Inhouse Client--    
--Update History :-    
------------------------------------------------------------------------------------------------------    
--SrNo.                        UpdatedDate                    UpdatedBy                     Description    
--1                            04-Sept-2023       Kruti tur                     Added selection join & @PriorityID for leader board-9798.    
--2                            26-March-2024      Shailesh Desai    Get The Record Based on slect the Parent role based User when select the Director of Fulfillment & Client Engagement Role. CAB ID 10366    
 */    
 @CompanyID INT = 1,    
 @ClientAccountTypeID INT = 0,    
 @LogInUserID INT = 0,    
 @ClubID INT = 0,      
 @RoleID INT = 0,    
 @UserIDs VARCHAR(2000) = NULL,    
 @MspMasterID INT = 0,    
 @ClientIDs VARCHAR(2000) = NULL,    
 @PriorityID INT = 0,    
 @CountryID INT = 0    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
  
  -- Initialize values to NULL for cleaner filter handling  
  IF @ClientAccountTypeID = 0 SET @ClientAccountTypeID = NULL;    
  IF @ClubID = 0 SET @ClubID = NULL;    
  IF @MspMasterID = 0 SET @MspMasterID = NULL;    
  IF @CountryID = 0 SET @CountryID = NULL;    
  IF @PriorityID IS NULL SET @PriorityID = 0;    
  IF ISNULL(@UserIDs, '') IN ('', '""') SET @UserIDs = NULL;    
  IF ISNULL(@ClientIDs, '') IN ('', '""') SET @ClientIDs = NULL;  
  
  DECLARE @IsClient INT = IIF(@ClientIDs IS NOT NULL, 1, 0);    
  
  DECLARE @Role_DirectorofFulfillmentandClientEngagement INT;    
  SELECT @Role_DirectorofFulfillmentandClientEngagement = CONVERT(INT, KeyValue)    
  FROM AppConfig WITH(NOLOCK)    
  WHERE KeyText = 'Role.DirectorFulfillment' AND CompanyID = @CompanyID;    
  
  -- Temp user list    
  DECLARE @UserTemp TABLE (UserID INT PRIMARY KEY);    
  
  IF @UserIDs IS NOT NULL    
  BEGIN    
    IF (@RoleID = @Role_DirectorofFulfillmentandClientEngagement)    
    BEGIN    
      INSERT INTO @UserTemp(UserID)    
      SELECT d.UserID    
      FROM UserReportAuthority d WITH(NOLOCK)    
      INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = d.UserID    
      WHERE d.ParentUserID IN (SELECT Data FROM dbo.Split(@UserIDs, ','))    
        AND UM.RoleID IN (2, 33, 34)    
        AND d.UserID NOT IN (SELECT Data FROM dbo.Split(@UserIDs, ','));    
    END    
    ELSE    
    BEGIN    
      INSERT INTO @UserTemp(UserID)    
      SELECT Data FROM dbo.Split(@UserIDs, ',');    
    END    
  END    
  ELSE IF @RoleID > 0    
  BEGIN    
    IF (@RoleID = @Role_DirectorofFulfillmentandClientEngagement)    
    BEGIN    
      INSERT INTO @UserTemp(UserID)    
      SELECT d.UserID    
      FROM UserReportAuthority d WITH(NOLOCK)    
      INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = d.UserID    
      WHERE d.ParentUserID IN (SELECT UserID FROM UserRoles WHERE RoleID = @RoleID)    
        AND UM.IsActive = 1    
        AND UM.RoleID IN (2, 33, 34)    
        AND d.UserID NOT IN (SELECT UserID FROM UserRoles WHERE RoleID = @RoleID);    
    END    
    ELSE    
    BEGIN    
      INSERT INTO @UserTemp(UserID)    
      SELECT DISTINCT UM.UserID    
      FROM UserMaster UM WITH(NOLOCK)    
      INNER JOIN RoleMaster RM WITH(NOLOCK) ON RM.RoleID = UM.RoleID    
      WHERE UM.IsActive = 1    
        AND (  
             (@RoleID = 2 AND (UM.RoleID IN (2, 21, 29, 33, 34) OR UM.UserID = 444))    
          OR (@RoleID = 11 AND UM.RoleID IN (11, 12, 28, 30))    
          OR (@RoleID = 14 AND UM.RoleID IN (13, 14))    
          OR (@RoleID = 10 AND UM.RoleID IN (10, 31, 32, 37))    
          OR (@RoleID = 8 AND UM.RoleID IN (8, 35, 36))    
        );    
    END    
  END    
  ELSE    
  BEGIN    
    INSERT INTO @UserTemp(UserID)    
    SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE IsActive = 1;    
  END    
  
  -- Temp requirement list    
  CREATE TABLE #TempClientAccountRequirement(RequirementID INT PRIMARY KEY);    
  
  INSERT INTO #TempClientAccountRequirement(RequirementID)    
  SELECT DISTINCT RM.RequirementID    
  FROM RequirementMaster RM WITH(NOLOCK)    
  INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID = CLIENT.ClientID    
  LEFT JOIN CountryMaster COUNTRY WITH(NOLOCK) ON RM.CountryID = COUNTRY.CountryID    
  LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID = RM.CategoryID    
  LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID = RM.RequirementID    
  LEFT JOIN RequirementAssignTxn RAT WITH(NOLOCK) ON RAT.RequirementID = RM.RequirementID    
  WHERE   
        -- Account Type  
        (@ClientAccountTypeID IS NULL OR CLIENT.ClientAccountTypeID = @ClientAccountTypeID)    
    AND (@ClubID IS NULL OR CM.ClubID = @ClubID)    
    AND (@IsClient = 0 OR RM.ClientID IN (SELECT Data FROM dbo.Split(@ClientIDs, ',')))    
    AND RM.ClientID <> 110    
    AND CLIENT.MSPMasterID = ISNULL(@MSPMasterID, CLIENT.MSPMasterID)    
    AND RM.CompanyID = @CompanyID    
    AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)    
    AND (  
         (@PriorityID > 0 AND RAT.PriorityID = @PriorityID)    
      OR (@PriorityID = 0)    
    )    
    AND (  
         (@RoleID = 0)    
      OR (@RoleID = 2 AND RT.AccountManager IN (SELECT UserID FROM @UserTemp))    
      OR (@RoleID = 11 AND RT.SDMID IN (SELECT UserID FROM @UserTemp))    
      OR (@RoleID = 14 AND RT.TeamLead IN (SELECT UserID FROM @UserTemp))    
      OR (@RoleID = 8 AND RAT.UserID IN (SELECT UserID FROM @UserTemp))    
      OR (@RoleID = @Role_DirectorofFulfillmentandClientEngagement AND RT.AccountManager IN (SELECT UserID FROM @UserTemp))    
    );    
  
  SELECT RequirementID FROM #TempClientAccountRequirement OPTION(RECOMPILE);    
  
  DROP TABLE #TempClientAccountRequirement;    
  
  SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH    
END

GO

