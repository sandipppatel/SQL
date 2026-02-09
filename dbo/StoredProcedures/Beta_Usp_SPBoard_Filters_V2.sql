
CREATE PROCEDURE [Beta_Usp_SPBoard_Filters_V2]   
 /*  
 Author  : Nehal.  
 Created On : 05/28/2021  
 Description : Get Requirement ID's based on SP Board Filters...  
 Parameters :   
 Exec [Beta_Usp_SPBoard_Filters_V2]   
  @CompanyID = 1,   
  @ClientAccountTypeID = 0,   
  @LogInUserID = 1078,  
  @ClubID = 1   
  
History Changes :   
SRNo  Changed Date   Changed By    Description     
1   26/March/2024   Shailesh Desai   Get The Record Based on slect the Parent role based User when select the Director of Fulfillment & Client Engagement Role. CAB ID 10366  
 */  
 @CompanyID INT  = 0  
 ,@ClientAccountTypeID INT=0  
 ,@LogInUserID INT=0  
 ,@ClubID INT=0  
 ,@PriorityID INT=0  
 ,@RoleID INT=0  
 ,@UserIDs VARCHAR(2000)=NULL  
 ,@MspMasterID INT=0  
 ,@ClientIDs VARCHAR(2000)=NULL  
 ,@CountryID INT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @Role_DirectorofFulfillmentandClientEngagement INT = 0  
  SELECT @Role_DirectorofFulfillmentandClientEngagement = CONVERT(INT, KeyValue)  from AppConfig WITH(NOLOCK) where KeyText='Role.DirectorFulfillment' and CompanyID = @CompanyID  
  
  
  IF @ClientAccountTypeID=0  
   BEGIN  
    SET @ClientAccountTypeID=NULL  
   END  
   IF @ClubID=0  
    BEGIN  
     SET @ClubID=NULL  
    END  
    -- Priority   
     --IF @PriorityID IS NULL   
     -- BEGIN   
     --   SET @PriorityID=0  
     -- END  
   --Roles and Users  
   IF @UserIDs = ''  
    BEGIN  
     SET @UserIDs = null;  
    END  
  
   --Country  
   IF @CountryID=0  
    BEGIN  
     SET @CountryID=NULL  
    END  
  
   DECLARE @UserTemp TABLE (UserID INT);  
  
   IF @UserIDs IS NOT NULL AND @UserIDs <> '' AND @UserIDs <> '""'  
    BEGIN  
     IF(@RoleID = @Role_DirectorofFulfillmentandClientEngagement)  
      BEGIN  
       INSERT INTO @UserTemp(UserID)  
       SELECT d.UserID  
       FROM    UserReportAuthority d WITH(NOLOCK)   
       INNER JOIN  UserMaster UM WITH(NOLOCK) ON UM.UserID = d.UserID  
       WHERE   d.ParentUserID IN (SELECT Data FROM DBO.Split(@UserIDs, ',')) AND UM.RoleID IN(2, 33, 34)  AND d.UserID NOT IN (SELECT Data FROM DBO.Split(@UserIDs, ','))  
      END  
     ELSE  
      BEGIN  
       INSERT INTO @UserTemp(UserID)  
       SELECT Data   
       FROM DBO.Split(@UserIDs, ',')  
      END                
    END  
   ELSE IF @RoleID>0  
    BEGIN  
     IF(@RoleID = @Role_DirectorofFulfillmentandClientEngagement)  
      BEGIN  
       INSERT INTO @UserTemp(UserID)         
       SELECT d.UserID   
       FROM    UserReportAuthority d  WITH(NOLOCK)   
       INNER JOIN USERMASTER UM WITH(NOLOCK) ON UM.USERID = d.USERID  
       WHERE   d.ParentUserID IN (SELECT UserID from UserRoles WITH(NOLOCK)   
              WHERE RoleID = @RoleID)   
			AND UM.IsActive = 1 
			------------------AND UM.CompanyID= @CompanyID  
			AND UM.RoleID IN(2, 33, 34) AND d.UserID NOT IN (SELECT UserID from UserRoles WITH(NOLOCK) WHERE RoleID = @RoleID)         
      END  
     ELSE  
      BEGIN  
       INSERT INTO @UserTemp(UserID)  
       SELECT DISTINCT UM.UserID  
       FROM UserMaster UM WITH (NOLOCK)   
        INNER JOIN RoleMaster RM WITH (NOLOCK)   
         ON RM.RoleID=UM.RoleID  
       WHERE ------------------UM.CompanyID= @CompanyID  AND
			 (((@RoleID = 2) AND (UM.RoleID IN (2,21,29,33,34) OR  UM.userID=444)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager  
			OR ((@RoleID = 11) AND UM.RoleID IN (11,12,28,30))--Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery  
			OR ((@RoleID = 14) AND UM.RoleID IN (13,14)) -- Team Leader,Assistance Team Lead  
			OR ((@RoleID = 10) AND UM.RoleID IN (10,31,32,37)) --Search Associate,Sr. Search Associate,Jr. Search Associate,Search Associate Team Lead  
			OR ((@RoleID=8) AND UM.RoleID in (8,35,36))--Recruiter,Sr. Recruiter,Jr. Recruiter  
			)  
			AND um.IsActive=1   
      END  
           
    END  
   ELSE   
    BEGIN  
     INSERT INTO @UserTemp(UserID)  
     SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE IsActive=1   
    END  
   --MSPs and Clients  
   IF @MspMasterID=0  
    BEGIN  
     SET @MspMasterID=NULL  
    END  
   IF @ClientIDs = '' OR @ClientIDs = '""'  
    BEGIN  
     SET @ClientIDs = null;  
    END  
   DECLARE @IsClient INT=0  
   IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')  
    BEGIN  
     SET @IsClient = 1;  
    END  
  --END  
  
  CREATE Table #TempClientAccountRequirement(RequirementID int)  
  INSERT INTO #TempClientAccountRequirement  
    SELECT distinct RM.RequirementID  
     FROM RequirementMaster RM WITH(NOLOCK)   
      INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID = CLIENT.ClientID  
      INNER JOIN CountryMaster COUNTRY WITH(NOLOCK) ON RM.CountryID = COUNTRY.CountryID  
      --Filters--  
      LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID = RM.CategoryID  
      LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID = RM.RequirementID  
      LEFT JOIN RequirementAssignTxn RAT WITH(NOLOCK) ON RAT.RequirementID = RM.RequirementID  
      --LEFT JOIN Selection S WITH(NOLOCK) ON S.RequirementID = RM.RequirementID --AND S.PriorityID=@PriorityID  
     WHERE CLIENT.ClientAccountTypeID = ISNULL(@ClientAccountTypeID, CLIENT.ClientAccountTypeID)   
     AND CM.ClubID=ISNULL(@ClubID, CM.ClubID)  
     AND (((@RoleID = 0) AND (1=1)) OR ((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager  
       OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery  
       OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead  
       OR ((@RoleID=8) AND RAT.UserID IN(SELECT UserID FROM @UserTemp) )  
       OR ((@RoleID=@Role_DirectorofFulfillmentandClientEngagement) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp))  
      )  
     AND ((@IsClient=0 AND 1 = 1)   
      OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))  
      )  
     AND CLIENT.MSPMasterID=ISNULL(@MSPMasterID,CLIENT.MSPMasterID)  
     AND RM.CompanyID = @CompanyID  
     AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)  
	 AND RM.ClientID <> 110
     --AND ((@PriorityID > 0 and RAT.PriorityID = @PriorityID) OR ((@PriorityID is null or @PriorityID = 0 ) and 1= 1))  
  CREATE NONCLUSTERED INDEX [IX_#TempClientAccountRequirment_ReqID]  
    ON #TempClientAccountRequirement ([RequirementID]);  
  
  SELECT RequirementID FROM #TempClientAccountRequirement OPTION(RECOMPILE)  
    
  DROP TABLE #TempClientAccountRequirement;  
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

