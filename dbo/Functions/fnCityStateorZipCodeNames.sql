
CREATE FUNCTION [dbo].[fnCityStateorZipCodeNames](
     @zipcode VARCHAR(200)=NULL,
    @cities VARCHAR(200)=NULL,
    @states VARCHAR(200)=NULL
)
RETURNS VARCHAR(500) --DEC(10,2)
AS 
BEGIN
 

DECLARE @tmpz varchar(500),@tempc varchar(500),@temps VARCHAR(500)
DECLARE @tempzipcodes VARCHAR(500),@tempcities VARCHAR(500),@tempstates VARCHAR(500)
set @tmpz=''
SET @tempc=''
SET @temps=''
 --SELECT  value FROM [fnGetCityStateorZipCode_detail](@zipcode),'','')

 IF @zipcode IS NOT NULL OR @zipcode<>''
 BEGIN
  	 
		SELECT @tempzipcodes = STUFF((
			SELECT  DISTINCT ',' + CONCAT(vwz.ZIPCode, ' (', vwz.CityName, ','+vwz.StateShortName, ',', vwz.ZIPCode, ')')
             FROM vw_ZIPCodeMasterDetail vwz WITH (NOLOCK) 
             WHERE  vwz.zipcode IN (SELECT data from dbo.split(@zipcode,',')) for xml path('')),1,1,'')
END
ELSE 
BEGIN
	SET @tempzipcodes= NULL;
END

IF @cities IS NOT NULL OR @cities<>''
BEGIN
 
			SELECT @tempcities = STUFF((
			SELECT  DISTINCT ',' + CONCAT(cm.CityName, ' (', CM.CityName, ',', SM.StateShortName, ')')  
             FROM CityMaster cm WITH (NOLOCK)
			 INNER JOIN StateMaster SM  WITH (NOLOCK) ON CM.StateId  = SM.StateID
             WHERE  cm.CityID IN (SELECT data from dbo.split(@cities,',')) for xml path('')),1,1,'')
			 

 
END
ELSE
BEGIN
		SET @tempcities= NULL;
END

IF @states IS NOT NULL OR @states <>''
BEGIN
 
		SELECT @tempstates = STUFF((
			SELECT DISTINCT  ',' + CONCAT( sm.StateName, ',(', SM.StateShortName, ')')  
             FROM  StateMaster SM  WITH (NOLOCK)  
             WHERE sm.StateID IN (SELECT data from dbo.split(@states,',')) for xml path('')),1,1,'')
			 
				 

 
END
ELSE
BEGIN
	SET @tempstates= NULL;
END

	 RETURN (CONCAT(@tempzipcodes,@tempcities,@tempstates))
END

GO

