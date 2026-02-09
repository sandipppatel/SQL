CREATE FUNCTION [dbo].[fnCityStateorZipCode_newtest]
(
    @zipcode VARCHAR(200)=NULL,
	@cities VARCHAR(200)=NULL,
	@states VARCHAR(200)=NULL
   -- @countryid INT,
	--@id VARCHAR(10)= NULL
)
RETURNS @table TABLE (Value varchar(200))
AS
BEGIN
--IF (@cities IS NOT NULL OR @cities <>'')
--BEGIN
DECLARE @tmp varchar(500),@tmpzipcodenames VARCHAR(500)
SET @tmp = ''

IF (@cities IS NULL OR @cities='')
BEGIN 
  -- SELECT 1
    insert into @table
	SELECT 'abc' AS Name
END 
ELSE
--IF (@cities IS NOT NULL OR @cities <>'')
BEGIN
     IF CHARINDEX(',',@cities)=0
	 BEGIN
	  insert into @table
		 SELECT top 1 CONCAT(vwz.CityName, ' (', vwz.CityName, ',', vwz.StateShortName, ')') AS Name --New jer new jer, NJ
             FROM vw_ZIPCodeMasterDetail vwz WITH (NOLOCK)
			 INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON zcm.ZIPCode=vwz.ZIPCode
             WHERE vwz.CityID =@cities--IN (SELECT data from dbo.split(@cities,','))-- AND vwz.CountryID = @CountryID --CM.CompanyID = @CountryCompanyID
	 END
	 ELSE
	 BEGIN
	 INSERT INTO @table
--IF (@cities IS NOT NULL OR @cities <>'')
	
			 SELECT  DISTINCT CONCAT(vwz.CityName, ' (', vwz.CityName, ',', vwz.StateShortName, ')') AS Name --New jer new jer, NJ
             FROM vw_ZIPCodeMasterDetail vwz WITH (NOLOCK)
			 INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON zcm.ZIPCode=vwz.ZIPCode
             WHERE vwz.CityID IN (SELECT data from dbo.split(@cities,','))-- AND vwz.CountryID = @CountryID --CM.CompanyID = @CountryCompanyID
 --  END
	END  
 END
 IF (@states IS NULL OR @states='')
BEGIN 
-- PRINT 2
    insert into @table
	SELECT 'abc' AS Name
END
ELSE
  -- IF (@states IS NOT NULL OR @states <>'')
   BEGIN  
		IF CHARINDEX(',',@states)=0
		BEGIN
			insert into @table		  
             SELECT TOP 1--CONCAT('s-', CAST(StateID AS VARCHAR(20))) AS ID,
                      CONCAT(StateName, ' ', '(', StateShortName, ')') AS Name
             FROM vw_ZIPCodeMasterDetail vwz WITH (NOLOCK)
			 INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON zcm.ZIPCode=vwz.ZIPCode
             WHERE vwz.StateID=@states --IN (SELECT data from dbo.split(@states,',')) --AND vwz.CountryID = @CountryID --CompanyID = @CountryCompanyID
		END
		ELSE
		BEGIN		        
			insert into @table		  
             SELECT --CONCAT('s-', CAST(StateID AS VARCHAR(20))) AS ID,
                      DISTINCT CONCAT(StateName, ' ', '(', StateShortName, ')') AS Name
             FROM vw_ZIPCodeMasterDetail vwz WITH (NOLOCK)
			 INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON zcm.ZIPCode=vwz.ZIPCode
             WHERE vwz.StateID IN (SELECT data from dbo.split(@states,',')) --AND vwz.CountryID = @CountryID --CompanyID = @CountryCompanyID
     END 
   END

IF (@zipcode IS NULL OR @zipcode='')
BEGIN 
--PRINT 3
    insert into @table
	SELECT 'abc' AS Name
END
ELSE
  --  IF (@zipcode IS NOT NULL OR @zipcode <>'')
	BEGIN
		If CHARINDEX(',',@zipcode)=0
		BEGIN
			insert into @table	
	--SELECT @tmpzipcodenames
	         SELECT top 1--CONCAT('z-', CAST(ZCM.ZIPCode AS VARCHAR(20))) AS ID, --Chnage by Nevish, ZipCodeID to ZIPCode
                      CONCAT(vwz.ZIPCode, ' (', vwz.CityName, ','+vwz.StateShortName, ',', vwz.ZIPCode, ')') AS Name --08873 NewJer,NJ,08873
            FROM vw_ZIPCodeMasterDetail vwz WITH (NOLOCK)
			 INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON zcm.ZIPCode=vwz.ZIPCode
             WHERE vwz.ZIPCode=@zipcode --IN (SELECT data from dbo.Split(@zipcode,','))  --AND vwz.CountryID = @CountryID --  ZCM.CompanyID = @CountryCompanyID;
		END
		ELSE
		BEGIN
					 
	insert into @table	
	--SELECT @tmpzipcodenames
	         SELECT --CONCAT('z-', CAST(ZCM.ZIPCode AS VARCHAR(20))) AS ID, --Chnage by Nevish, ZipCodeID to ZIPCode
                      DISTINCT CONCAT(vwz.ZIPCode, ' (', vwz.CityName, ','+vwz.StateShortName, ',', vwz.ZIPCode, ')') AS Name --08873 NewJer,NJ,08873
            FROM vw_ZIPCodeMasterDetail vwz WITH (NOLOCK)
			 INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON zcm.ZIPCode=vwz.ZIPCode
             WHERE vwz.ZIPCode IN (SELECT data from dbo.Split(@zipcode,','))  --AND vwz.CountryID = @CountryID --  ZCM.CompanyID = @CountryCompanyID;
		END
					 
    END
return
end

GO

