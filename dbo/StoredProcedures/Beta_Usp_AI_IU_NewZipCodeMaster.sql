    
CREATE PROCEDURE [Beta_Usp_AI_IU_NewZipCodeMaster]      
--==============================================================      
--Author  : Sunil Jadhav      
--Created Date : 03-01-2025      
--Description : Insert New Zip code if not in table       
--Parameters : Exec [Beta_Usp_AI_IU_NewZipCodeMaster]       
--       @ZIPCodeID  = 0      
--       ,@ZIPCode= '1234'      
--       ,@CityID  = 0      
--       ,@CityName ='xyz'       
--       ,@StateID = 0      
--       ,@StateName ='abc'      
--       ,@StateShortName ='AB'      
--       ,@RegionID =0      
--       ,@CountryName  = 'India'      
--       ,@Latitude  = 40.7531326      
--       ,@Longitude = -75.124879      
--       ,@Timezone = NULL      
--       ,@DaylightSaving  = NULL      
--       ,@CompanyID =NULL      
--==============================================================      
--DECLARE       
 @ZIPCodeID INT = NULL     
 ,@ZIPCode VARCHAR(12) = NULL--'415403' ---'N1S 0E3'      
 ,@CityID INT = NULL--      
 ,@CityName VARCHAR(100)= NULL--'Sangali' ---'Cambridge'       
 ,@StateID INT = NULL--      
 ,@StateName VARCHAR(100)=NULL--'Maharashtra'       
 ,@StateShortName VARCHAR(3)=NULL      
 ,@RegionID INT=NULL--      
 ,@CountryName VARCHAR(55) = NULL--'India'  ---'Canada'      
 ,@Latitude NUMERIC(9, 6) = NULL--16.9875327 --- 43.3685276        
 ,@Longitude NUMERIC(9, 6) = NULL--74.2531465   --- -80.3439388     
 ,@Timezone INT = NULL      
 ,@DaylightSaving INT = NULL      
 ,@CompanyID TINYINT = 1      
AS      
BEGIN      
 BEGIN TRY      
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
  SET NOCOUNT ON      
  IF @RegionID = 0     
  BEGIN    
 SET @RegionID = null    
  END    
    
  DECLARE @ID INT      
  DECLARE @CountryID INT = (SELECT CountryID From CountryMaster WITH(NOLOCK) WHERE CountryName = @CountryName)      
 
 IF( @CountryID IS NOT NULL AND @CountryID <>'' AND  @CountryID >0)
 BEGIN
  IF (@CityID is null OR @CityID = 0) and (@CityName IS NOT NULL AND @CityName <> '')    
  BEGIN    
    
    
 Select top 1  @CityID = CITYM.CityID , @StateID =  SM.StateID from       
   dbo.CityMaster AS CITYM WITH(NOLOCK) LEFT OUTER JOIN    
                  dbo.StateMaster AS SM WITH(NOLOCK)ON SM.StateID = CITYM.StateID LEFT OUTER JOIN    
      dbo.CountryMaster AS CM WITH(NOLOCK) ON CM.CountryID = SM.CountryID    
    Where CITYM.CityName = @CityName and  CM.CountryName  =@CountryName    
    
  IF (@CityID is null OR @CityID = 0)      
  BEGIN    
   --Print 'Return back'    
   Select 0 msg    
       
  END    
  END    
    
    
      
    
  IF(@StateID=0 OR @StateID IS NULL Or @StateID ='')      
   BEGIN      
    SELECT @StateID=StateID FROM StateMaster SM WITH(NOLOCK) WHERE  StateName=@StateName      
     AND CompanyID=@CompanyID      
    IF(@StateID=0)      
     BEGIN      
      INSERT INTO StateMaster(StateName,StateShortName,CountryID,RegionID,CompanyID)      
      SELECT @StateName,@StateShortName,@CountryID,@RegionID,@CompanyID      
      
      SET @StateID=IDENT_CURRENT('StateMaster')      
     END      
   END      
  IF(@CityID=0 OR @CityID IS NULL AND @StateID>0)      
   BEGIN      
    SELECT @CityID=CityID FROM CityMaster WITH(NOLOCK) WHERE CityName=@CityName       
    AND StateID=@StateID       
    AND CompanyID=@CompanyID      
    IF(@CityID=0)      
     BEGIN      
      INSERT INTO CityMaster(CityName,StateID,CompanyID)      
      SELECT @CityName,@StateID,@CountryID      
      SET @CityID=IDENT_CURRENT('CityMaster')      
     END      
   END      
      
    
    
  IF(@ZIPCodeID is null OR @ZIPCodeID = 0) and (@ZIPCode IS NOT NULL AND @ZIPCode <> '')    
   BEGIN      
    SELECT @ZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCode = RTRIM(LTRIM(@ZIPCode))      
     AND CityID=@CityID      
     AND CompanyID=@CompanyID      
   END      
      
  IF (@ZIPCodeID is null OR @ZIPCodeID = 0) and (@ZIPCode IS NOT NULL AND @ZIPCode <> '')     
   BEGIN      
    INSERT INTO [dbo].ZIPCodeMaster (      
     ZIPCode      
     ,CityID      
     ,Latitude      
     ,Longitude      
     ,Timezone      
     ,DaylightSaving      
     ,CompanyID      
     )      
    VALUES (      
     @ZIPCode      
     ,@CityID      
     ,@Latitude      
     ,@Longitude      
     ,@Timezone      
     ,@DaylightSaving      
     ,@CompanyID      
     )      
    SET @ID = IDENT_CURRENT('ZIPCodeMaster')     
    
 --SELECT     
 --  @ZIPCode      
 --    ,@CityID      
 --    ,@Latitude      
 --    ,@Longitude      
 --    ,@Timezone      
 --    ,@DaylightSaving      
 --    ,@CompanyID    
    
    
   END      
 END     
SELECT @ID      
    
        SET NOCOUNT OFF      
 END TRY      
 BEGIN CATCH      
  EXEC uspErrorHandling        
 END CATCH;      
END

GO

