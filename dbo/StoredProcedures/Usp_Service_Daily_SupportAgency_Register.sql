

    
CREATE PROCEDURE [Usp_Service_Daily_SupportAgency_Register]     
/*    
 Author  : Shailesh Desai    
 Update date : 08/04/2025    
 Description : Get Support Agency Register list details...................    
  Parameters : Exec [Usp_Service_Daily_SupportAgency_Register]   1,500,2,N'2015-07-01',N'2016-07-30'       
*/    
AS           
BEGIN              
 BEGIN TRY    
  --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON    
  DECLARE @StartDate DATETIME = NULL -- '2016-01-01 00:00:00.000'    
  ,@EndDate DATETIME = NULL -- '2016-12-01 00:00:00.000'    
      
  IF (@StartDate IS NULL)    
   BEGIN    
    SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))    
   END    
       
  IF (@EndDate IS NULL)    
   BEGIN    
    SET @EndDate = GETDATE();    
   END    
  SELECT CM.CompanyName as [Supplier Name]    
   ,um.DisplayUserName as [Contact Person]    
   ,UM.WorkPhone as[Phone]    
   ,um.UserEmail as [Email]    
   ,City.CityName as [City]    
   ,States.StateName as [State]    
   ,us.CreatedDate as StartDate          
   FROM CompanyMaster CM WITH(NOLOCK)    
   INNER JOIN (    
    SELECT CompanyID,RoleID,Max(UserID) UserID from UserMaster WITH(NOLOCK)    
    GROUP BY CompanyID,RoleID    
   ) Users ON Users.CompanyID=cm.CompanyID --and Users.RoleID=3    
   INNER JOIN UserMaster UM WITH(NOLOCK)     
    ON UM.UserID=Users.UserID    
   LEFT JOIN (SELECT CompanyID,MAX(AddressID) AddressID FROM CompanyContactTxn WITH(NOLOCK)    
    GROUP BY CompanyID    
   )cct on cct.CompanyID=cm.CompanyID    
   LEFT JOIN AddressMaster am WITH(NOLOCK)    
    ON am.AddressID=cct.AddressID    
   LEFT JOIN ZIPCodeMaster zm WITH(NOLOCK)    
    ON zm.ZIPCodeID=am.ZIPCodeID    
   LEFT JOIN CityMaster city WITH(NOLOCK)    
    ON city.CityID=zm.CityID    
   LEFT JOIN StateMaster States WITH(NOLOCK)    
    ON States.StateID=city.StateID    
   INNER JOIN UserSubscription US WITH(NOLOCK)    
    ON US.CompanyID=CM.CompanyID    
   WHERE CAST(US.CreatedDate AS DATE)     
    BETWEEN  CAST(@StartDate as DATE)    
     AND   CAST(@EndDate AS DATE)    
  AND CM.CompanyID = 14  
   ORDER BY  CM.CompanyID  DESC     
    
  SELECT CM.CompanyName as [Supplier Name]    
   ,um.DisplayUserName as [Contact Person]    
   ,UM.WorkPhone as[Phone]    
   ,um.UserEmail as [Email]    
   ,City.CityName as [City]    
   ,States.StateName as [State]    
   ,us.CreatedDate as StartDate    
   FROM CompanyMaster CM WITH(NOLOCK)    
   INNER JOIN (    
    SELECT CompanyID,RoleID,Max(UserID) UserID from UserMaster WITH(NOLOCK)    
    GROUP BY CompanyID,RoleID    
   ) Users ON Users.CompanyID=cm.CompanyID --and Users.RoleID=3    
   INNER JOIN UserMaster UM WITH(NOLOCK)     
    ON UM.UserID=Users.UserID    
   LEFT JOIN (SELECT CompanyID,MAX(AddressID) AddressID FROM CompanyContactTxn WITH(NOLOCK)    
    GROUP BY CompanyID    
   )cct on cct.CompanyID=cm.CompanyID    
   LEFT JOIN AddressMaster am WITH(NOLOCK)    
    ON am.AddressID=cct.AddressID    
   LEFT JOIN ZIPCodeMaster zm WITH(NOLOCK)    
    ON zm.ZIPCodeID=am.ZIPCodeID    
   LEFT JOIN CityMaster city WITH(NOLOCK)    
    ON city.CityID=zm.CityID    
   LEFT JOIN StateMaster States WITH(NOLOCK)    
    ON States.StateID=city.StateID    
   LEFT JOIN UserSubscription US WITH(NOLOCK)    
    ON US.CompanyID=CM.CompanyID    
   WHERE CAST(CM.VerifyDate AS DATE)     
    BETWEEN  CAST(@StartDate as DATE)    
     AND   CAST(@EndDate AS DATE)    
    AND cm.IsVerify=1    
 AND CM.CompanyID = 14  
   ORDER BY  CM.CompanyID  DESC     
       
       
   SELECT CM.CompanyName as [Supplier Name]    
   ,um.DisplayUserName as [Contact Person]    
   ,UM.WorkPhone as[Phone]    
   ,um.UserEmail as [Email]    
   ,City.CityName as [City]    
   ,States.StateName as [State]    
   ,us.CreatedDate as StartDate    
   FROM CompanyMaster CM WITH(NOLOCK)    
   INNER JOIN (    
    SELECT CompanyID,RoleID,Max(UserID) UserID from UserMaster WITH(NOLOCK)    
    GROUP BY CompanyID,RoleID    
   ) Users ON Users.CompanyID=cm.CompanyID --and Users.RoleID=3    
   INNER JOIN UserMaster UM WITH(NOLOCK)     
    ON UM.UserID=Users.UserID    
   LEFT JOIN (SELECT CompanyID,MAX(AddressID) AddressID FROM CompanyContactTxn WITH(NOLOCK)    
    GROUP BY CompanyID    
   )cct on cct.CompanyID=cm.CompanyID    
   LEFT JOIN AddressMaster am WITH(NOLOCK)    
    ON am.AddressID=cct.AddressID    
   LEFT JOIN ZIPCodeMaster zm WITH(NOLOCK)    
    ON zm.ZIPCodeID=am.ZIPCodeID    
   LEFT JOIN CityMaster city WITH(NOLOCK)    
    ON city.CityID=zm.CityID    
   LEFT JOIN StateMaster States WITH(NOLOCK)    
    ON States.StateID=city.StateID    
   INNER JOIN UserSubscription US WITH(NOLOCK)    
    ON US.CompanyID=CM.CompanyID    
   WHERE isnull(cm.IsVerify,0)=0    
   AND CAST(CM.CreatedDate AS DATE)     
    BETWEEN  CAST(@StartDate as DATE)    
     AND   CAST(@EndDate AS DATE)    
  AND CM.CompanyID = 14  
   ORDER BY  CM.CompanyID  DESC     
         
  SET NOCOUNT OFF    
 END TRY           
 BEGIN CATCH    
   EXEC uspErrorHandling    
 END CATCH;    
END

GO

