          
CREATE PROCEDURE [dbo].[Beta_usp_Report_UserByRole]          
/*          
Author  : Haresh           
Updated NO  : 03/10/2017          
Description : Retrive the [Beta_usp_Report_UserByRole]          
 EXEC Beta_usp_Report_UserByRole 1,1,1,1081,5          
          
Updated ON : 10 May 2022          
Updated By Sweta           
Added Role By 9 sec as well           
IF(@UserRoleID NOT IN (36,8,35,13,14,11,28,43,30) AND @RoleBy=9) -- Added By Sweta 10 May 2022 -- When UserRoles IN ATR,TR,Sr.TR,ATL,TL,SDM,ASDM,Ass.Director,Director They must not be able to see each other's report for other roles we need list of all the
  
    
      
        
          
 users          
  SET @RoleBy=5          
----------------------------------------------------------------------------------------------------          
Update History :-          
----------------------------------------------------------------------------------------------------          
SrNo.   UpdatedDate      UpdatedBy                   Description          
1.    14 Feb 2024      Ravisha      add condition for showing Rangam Cares Representative as in Rangam Cares Hired Page          
2.    13 March 2024     Shailesh     add condition for showing Director of Fulfillment & Client Engagement in Account Manager Performance Report Page          
2.    27 May 2024      Brijesh      Altered SA user select condition        
3.    20th Nov 2024    Drashti      Change to provide user performace all user access to Sunil and Sudeep        
4.    6th Jan 2025    Drashti     to add users in RangamCares drp as per Prakshal's email for roleID = 10, for UserID (316,2139,252,1389,2023,1675,1854,444)        
6.    28th Jan 2025    Brijesh     Show all users based on userlogin(Added @RoleBy = 12 case)       
7.    25 feb 2025     chaitali shinde    Show all users based on Comapny(Added @RoleBy = 13 case)       
----------------------------------------------------------------------------------------------------*/          
          
 @CompanyID TINYINT=NULL          
 ,@RoleID INT=NULL          
 ,@ClientAccountTypeID INT=NULL          
 ,@UserID INT=NULL          
 ,@RoleBy Int=0          
 ,@ProgramID INT = 0          
AS          
BEGIN          
 BEGIN TRY          
          
 DECLARE @Role_DirectorofFulfillmentandClientEngagement INT = 0          
 SELECT @Role_DirectorofFulfillmentandClientEngagement = CONVERT(INT, KeyValue)  from AppConfig WITH(NOLOCK) where KeyText='Role.DirectorFulfillment' and CompanyID = @CompanyID          
          
          
 IF @RoleID=0          
  BEGIN          
   SET @RoleID=NULL          
  END          
           
 Declare @UserRoleID INT=0,@IsUpperRole BIT=1          
 select @UserRoleID=RoleID from UserMaster WITH (NOLOCK)  where UserID=@UserID          
 IF @UserRoleID in (8,36,35,10,31,32,37)--in SA,Recruiter           
  BEGIN          
   SET @IsUpperRole=0           
  END          
 --ELSE IF @UserRoleID in (14,34,35,28) --in TL then all user          
 -- BEGIN          
 --  SET @RoleBy=7           
 -- END          
          
          
           
              
  IF(@UserRoleID NOT IN (36,8,35,13,14,11,28,43,30) AND @RoleBy=9 AND @RoleBy <> 12) -- Added By Sweta 10 May 2022 -- When UserRoles IN ATR,TR,Sr.TR,ATL,TL,SDM,ASDM,Ass.Director,Director They must not be able to see each other's report for other roles weneed list of all the users            
  BEGIN        
 SET @RoleBy=5         
  END        
 ELSE IF(@UserRoleID IN(30) AND @RoleBy=9 AND @RoleBy <> 12) --Added by Drashti on Nov 20th 2024 for User Performace report for Directors        
  BEGIN        
   SET @RoleBy=6          
  END        
          
          
 IF @ClientAccountTypeID=0          
  BEGIN          
   SET @ClientAccountTypeID=NULL          
  END          
           
 IF @RoleBy=0           
  BEGIN          
   SELECT DISTINCT UM.UserID,DisplayUserName=DisplayUserName + '-' + RM.RoleName,Ur.RoleID,RM.RoleName           
   FROM UserMaster UM WITH (NOLOCK)           
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON um.UserID=uct.UserID           
    INNER JOIN UserRoles UR WITH (NOLOCK)           
     ON ur.UserID=um.UserID          
    INNER JOIN RoleMaster RM WITH (NOLOCK)        
     ON RM.RoleID=UR.RoleID          
   WHERE uct.CompanyID= @CompanyID 
	AND RM.CompanyUserTypeID=1
    AND UM.roleID Not IN(1,4,7,9,16,18,19,20,38)          
    AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    AND uct.IsActive=1          
   ORDER BY DisplayUserName + '-' + RM.RoleName ASC          
  END           
 ELSE IF @RoleBy=1 --By SA          
  BEGIN          
  IF @ProgramID <> 2          
    BEGIN          
          
   SELECT DISTINCT UM.UserID,DisplayUserName,Ur.RoleID,RM.RoleName           
   FROM UserMaster UM WITH (NOLOCK)           
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON um.UserID=uct.UserID           
    INNER JOIN UserRoles UR WITH (NOLOCK)           
     ON ur.UserID=um.UserID          
    INNER JOIN RoleMaster RM WITH (NOLOCK)           
     ON RM.RoleID=UR.RoleID          
   WHERE uct.CompanyID= @CompanyID          
    AND UR.RoleID IN (10,31,32,37) --Search Associate          
    AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    AND uct.IsActive=1          
   ORDER BY DisplayUserName ASC          
          
   END          
   ELSE -- SourceAbled Users          
   BEGIN          
   SELECT DISTINCT UM.UserID,DisplayUserName,UM.RoleID,RM.RoleName,UM.IsInternal           
   FROM UserMaster UM WITH (NOLOCK)           
    --INNER JOIN SourceAbled.DBO.UserCompanyTxn uct WITH (NOLOCK)           
    -- ON um.UserID=uct.UserID           
    INNER JOIN RoleMaster RM WITH (NOLOCK)           
     ON RM.RoleID=UM.RoleID           
   WHERE        
   --uct.CompanyID= @CompanyID          
    --AND UR.RoleID IN (10,31,32,37) --Search Associate          
    --AND         
	RM.CompanyUserTypeID = 1 AND ISNULL(UM.IsInternal,0) = 0 --All SA Team Users          
    --AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    --AND uct.IsActive=1          
   ORDER BY DisplayUserName ASC          
   END          
          
  END          
 ELSE IF @RoleBy=5 --Recruiter AND TeamLead          
  BEGIN          
            
   SELECT DISTINCT UM.UserID,DisplayUserName ,UM.RoleID,RM.RoleName           
   FROM UserMaster UM WITH (NOLOCK)           
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON um.UserID=uct.UserID           
    INNER JOIN RoleMaster RM WITH (NOLOCK)           
     ON RM.RoleID=UM.RoleID          
   WHERE uct.CompanyID= @CompanyID          
    --Recruiter/Team Lead/associate service deleivery manager          
    --AND ((@IsUpperRole=1 AND UM.RoleID IN (8,36,35,14,13,28,11,12))           
    -- OR (@IsUpperRole=0 AND UM.RoleID IN(8,36,35,10,31,32,37)))   
  AND UM.RoleID IN(8,36,35,10,31,32,37)  
    --AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    AND uct.IsActive=1          
  -- ORDER BY  UM.Role,DisplayUserName ASC       
    ORDER BY DisplayUserName ASC      
  END          
 ELSE IF @RoleBy=6 --Recruiter,Team Lead And Account Manager          
  BEGIN          
   SELECT DISTINCT UM.UserID,DisplayUserName=DisplayUserName + '-' + RM.RoleName,UM.RoleID,RM.RoleName           
   FROM UserMaster UM WITH (NOLOCK)           
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON um.UserID=uct.UserID           
    INNER JOIN RoleMaster RM WITH (NOLOCK)           
     ON RM.RoleID=UM.RoleID          
   WHERE uct.CompanyID= @CompanyID          
    AND UM.RoleID IN (8,34,35,36,14,13,28,2,33,34,11,12,28,30) ----Recruiter,Team Lead And Account Manager,Service Delivery Manager          
    AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    AND uct.IsActive=1          
   ORDER BY UM.RoleID,DisplayUserName + '-' + RM.RoleName ASC          
  END          
          
 ELSE IF @RoleBy=2 --By TeamLead          
  BEGIN          
   SELECT DISTINCT UM.UserID,DisplayUserName=DisplayUserName + '-' + RM.RoleName,Ur.RoleID,RM.RoleName           
   FROM UserMaster UM WITH (NOLOCK)           
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON um.UserID=uct.UserID           
    INNER JOIN UserRoles UR WITH (NOLOCK)           
     ON ur.UserID=um.UserID          
    INNER JOIN RoleMaster RM WITH (NOLOCK)           
     ON RM.RoleID=UR.RoleID          
   WHERE uct.CompanyID= @CompanyID          
    AND UR.RoleID IN (14,13,28) --Team Lead/associate service deleivery manager          
    AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    AND uct.IsActive=1          
   ORDER BY DisplayUserName + '-' + RM.RoleName ASC          
  END          
           
 ELSE IF @RoleBy=4 ----Account Manager          
  BEGIN          
   SELECT DISTINCT UM.UserID,DisplayUserName ,UM.RoleID,RM.RoleName           
   FROM UserMaster UM WITH (NOLOCK)           
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON um.UserID=uct.UserID           
    INNER JOIN RoleMaster RM WITH (NOLOCK)           
 ON RM.RoleID=UM.RoleID          
   WHERE uct.CompanyID= @CompanyID              
    AND UM.RoleID IN (2,33,34)          
    AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    AND uct.IsActive=1          
   ORDER BY  UM.RoleID,DisplayUserName ASC          
  END          
 ELSE IF @RoleBy=7 ----Recruiter/Team Lead/associate service deleivery manager/SA          
  BEGIN          
   SELECT DISTINCT UM.UserID,DisplayUserName ,UM.RoleID,RM.RoleName           
   FROM UserMaster UM WITH (NOLOCK)           
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON um.UserID=uct.UserID           
    INNER JOIN RoleMaster RM WITH (NOLOCK)           
     ON RM.RoleID=UM.RoleID          
   WHERE uct.CompanyID= @CompanyID          
    --Recruiter/Team Lead/associate service deleivery manager/SA          
    AND ((@IsUpperRole=1 AND UM.RoleID IN (8,10,36,35,14,13,28,12)) OR (@IsUpperRole=0 AND UM.RoleID IN(8,10,36,35,10,31,32,37)))          
    AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    AND uct.IsActive=1          
   ORDER BY  UM.RoleID,DisplayUserName ASC          
  END          
 ELSE IF @RoleBy=8 ----Service Delivery Manager          
  BEGIN          
   SELECT DISTINCT UM.UserID,DisplayUserName = DisplayUserName + '-' + RM.RoleName ,UM.RoleID,RM.RoleName           
   FROM UserMaster UM WITH (NOLOCK)           
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON um.UserID=uct.UserID           
    INNER JOIN RoleMaster RM WITH (NOLOCK)           
     ON RM.RoleID=UM.RoleID          
   WHERE uct.CompanyID= @CompanyID          
    --Account manager and Service Delivery Manager and Bussiness Development Manager          
    AND  UM.RoleID IN (2,33,34,11,12,28,30,24)          
    AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    AND uct.IsActive=1          
   ORDER BY  UM.RoleID,DisplayUserName ASC          
  END          
 ELSE IF @RoleBy=9 ----Recruiter AND TeamLead based On UserLogin          
  BEGIN          
          
  ;WITH Selects AS (          
   SELECT d.userID,isnull(@UserID,ParentUserID) as ParentUserID          
   FROM UserReportAuthority d          
   WHERE d.UserID = isnull(@UserID,d.userID)          
            
   UNION ALL          
          
   SELECT t.UserID, CASE when t.ParentUserID <> @userID THEN @userID ELSE isnull(@UserID,t.ParentUserID) END          
   FROM UserReportAuthority t INNER JOIN          
   Selects s ON t.ParentUserID = s.userID and          
   ((@UserID IS NULL AND t.CompanyID=0) OR (@UserID IS NOT NULL AND t.CompanyID=1)))          
          
   SELECT DISTINCT UM.UserID,DisplayUserName ,UM.RoleID,RM.RoleName ,ISNULL(ParentUserID,um.UserID) as ReportingTo          
   FROM Selects s           
   INNER JOIN UserMaster UM WITH(NOLOCK) ON S.Userid = UM.Userid           
   INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
        ON um.UserID=uct.UserID           
       INNER JOIN RoleMaster RM WITH (NOLOCK)           
        ON RM.RoleID=UM.RoleID          
   WHERE           
	uct.CompanyID= 1 AND ((@IsUpperRole=1 AND UM.RoleID IN (8,36,35,14,13,28,11,12))           
       OR (@IsUpperRole=0 AND UM.RoleID IN(8,36,35,10,31,32,37)))          
   AND uct.ClientAccountTypeID=ISNULL(1,uct.ClientAccountTypeID)          
       AND um.IsActive=1          
     AND uct.IsActive=1          
   ORDER BY  UM.RoleID,DisplayUserName ASC          
          
  END          
 ELSE IF @RoleBy=10 --By RangamCares Rep          
  BEGIN          
   SELECT DISTINCT UM.UserID,DisplayUserName,Ur.RoleID,RM.RoleName           
   FROM UserMaster UM WITH (NOLOCK)           
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON um.UserID=uct.UserID           
    INNER JOIN UserRoles UR WITH (NOLOCK)           
     ON ur.UserID=um.UserID          
    INNER JOIN RoleMaster RM WITH (NOLOCK)           
     ON RM.RoleID=UR.RoleID          
   WHERE uct.CompanyID= @CompanyID          
    AND (UR.RoleID IN (23) OR UM.UserID IN(1568,334) OR (UM.UserID IN(316,2139,1675,1854) AND UR.RoleID =2) OR (UM.UserID IN(2023,1389) AND UR.RoleID =34))--Rangam Cares REP          
    AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    AND uct.IsActive=1          
   ORDER BY DisplayUserName ASC          
  END          
 ELSE IF @RoleBy=11 --By Director of Fulfillment & Client Engagement Role          
  BEGIN          
   SELECT DISTINCT UM.UserID,DisplayUserName,Ur.RoleID,RM.RoleName           
   FROM UserMaster UM WITH (NOLOCK)           
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)           
     ON um.UserID=uct.UserID           
    INNER JOIN UserRoles UR WITH (NOLOCK)           
     ON ur.UserID=um.UserID          
    INNER JOIN RoleMaster RM WITH (NOLOCK)           
     ON RM.RoleID=UR.RoleID          
   WHERE uct.CompanyID= @CompanyID          
    AND (UR.RoleID IN (@Role_DirectorofFulfillmentandClientEngagement))--Director of Fulfillment & Client Engagement Role          
    AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)          
    AND um.IsActive=1          
    AND uct.IsActive=1          
   ORDER BY DisplayUserName ASC          
  END          
         
 ELSE IF @RoleBy=12 ----All Users based On UserLogin            
  BEGIN            
  ;WITH Selects AS (            
   SELECT d.userID,isnull(@UserID,ParentUserID) as ParentUserID            
   FROM UserReportAuthority d            
   WHERE d.UserID = isnull(@UserID,d.userID)            
              
   UNION ALL            
            
   SELECT t.UserID, CASE when t.ParentUserID <> @userID THEN @userID ELSE isnull(@UserID,t.ParentUserID) END            
   FROM UserReportAuthority t INNER JOIN            
   Selects s ON t.ParentUserID = s.userID and            
   ((@UserID IS NULL AND t.CompanyID=0) OR (@UserID IS NOT NULL AND t.CompanyID=1)))            
            
   SELECT DISTINCT UM.UserID,DisplayUserName ,UM.RoleID,RM.RoleName ,ISNULL(ParentUserID,um.UserID) as ReportingTo            
   FROM Selects s             
   INNER JOIN UserMaster UM WITH(NOLOCK) ON S.Userid = UM.Userid             
   INNER JOIN UserCompanyTxn uct WITH (NOLOCK)             
        ON um.UserID=uct.UserID             
       INNER JOIN RoleMaster RM WITH (NOLOCK)             
        ON RM.RoleID=UM.RoleID            
   WHERE             
   uct.CompanyID= @CompanyID         
   --AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)            
       AND um.IsActive=1            
     AND uct.IsActive=1            
   ORDER BY  UM.RoleID,DisplayUserName ASC            
            
  END           
          
  ELSE IF @RoleBy=13 ----All Users based on company            
  BEGIN            
   SELECT DISTINCT UM.UserID,DisplayUserName ,UM.RoleID,RM.RoleName,RM.CompanyUserTypeID FROM UserMaster UM           
   INNER JOIN RoleMaster RM WITH(NOLOCK) ON RM.RoleID = UM.RoleID            
   INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON um.UserID=uct.UserID           
    WHERE           
   uct.CompanyID= @CompanyID        
   AND UM.roleID Not IN (1,4,5,17,18,19,20,26,27,38,39,41,47,48,49,50,52)       
    AND Rm.CompanyUserTypeID=1
       AND um.IsActive=1          
    AND uct.IsActive=1          
   ORDER BY  UM.RoleID,DisplayUserName ASC    
  END    
  ELSE IF @RoleBy=14 ----All Users based on company            
  BEGIN            
   SELECT DISTINCT UM.UserID,DisplayUserName ,UM.RoleID,RM.RoleName,RM.CompanyUserTypeID FROM UserMaster UM           
   INNER JOIN RoleMaster RM WITH(NOLOCK) ON RM.RoleID = UM.RoleID            
   INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON um.UserID=uct.UserID           
   WHERE             
   uct.CompanyID= @CompanyID            
    AND UM.roleID IN (10,2,28,8,14)         
    --AND uct.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,uct.ClientAccountTypeID)             
       AND um.IsActive=1            
     AND uct.IsActive=1            
   ORDER BY  UM.RoleID,DisplayUserName ASC      
  END          
  ELSE IF @RoleBy=15 ----All Users based on company            
  BEGIN            
   SELECT DISTINCT UM.UserID,DisplayUserName ,UM.RoleID,RM.RoleName,RM.CompanyUserTypeID FROM UserMaster UM           
   INNER JOIN RoleMaster RM WITH(NOLOCK) ON RM.RoleID = UM.RoleID            
   INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON um.UserID=uct.UserID           
   WHERE             
   uct.CompanyID= @CompanyID            
    AND UM.roleID IN (2,28,14)         
     AND um.IsActive=1            
     AND uct.IsActive=1            
   ORDER BY  UM.RoleID,DisplayUserName ASC            
           
  END     
  ELSE IF @RoleBy=16----All Users based on company for admin           
  BEGIN            
   SELECT DISTINCT UM.UserID,DisplayUserName ,UM.RoleID,RM.RoleName,RM.CompanyUserTypeID FROM UserMaster UM           
   INNER JOIN RoleMaster RM WITH(NOLOCK) ON RM.RoleID = UM.RoleID            
   INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON um.UserID=uct.UserID           
   WHERE             
   uct.CompanyID= @CompanyID            
      AND um.IsActive=1            
     AND uct.IsActive=1        
      
    AND Rm.CompanyUserTypeID=1              
   ORDER BY  UM.RoleID,DisplayUserName ASC            
           
             
           
  END     
 END TRY          
          
 BEGIN CATCH          
  EXEC uspErrorHandling          
 END CATCH;          
END

GO

