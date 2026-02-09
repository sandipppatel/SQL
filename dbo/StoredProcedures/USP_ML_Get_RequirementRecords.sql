CREATE PROCEDURE [USP_ML_Get_RequirementRecords] 

/*
Author		 : Mehul
Updated On	 : 29/03/2019
Description	 : Fecth records for Requirement
Parameters	 : exec [USP_ML_Get_RequirementRecords]  66535

Input:
Job ID: DB > JD, Title, Skills, Experience, Must have Skills, Responsibilities, Education / Qualification, Certification
Company > All, Individual company 
Location > City, state, zip code (with Radius)
Job open date (Duration from) > Weekly, This month,… Only open jobs
Note: Expire jobs can be visible at the end of the results
Sorting option: Title, Skill, Date, location, Company
65707
Output: TSC Layout
JD
Title
Skills
Company
Location (City, state, zip code)
Experience
Must have Skills
Responsibilities
Education / Qualification
Certification
SELECT * FROM RequirementMaster where RequirementID = 65707
SELECT * FROM RequirementSearchString where RequirementID = 62529
SELECT * FROM RequirementLocation where RequirementID = 65707
SELECT * FROM RequirementOtherLocation where RequirementID = 65707
SELECT top 50 * FROM Errorhandling where RequirementID = 62529

DECLARE 
*/
@RequirementID INT = 0,
@ClientName varchar(255) = '-',
@Miles INT  = 10
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @Time DATETIME= getdate();
		   DECLARE @RChillyStr VARCHAR(max) = '';


		    IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL
				BEGIN
					DROP TABLE #tmpZip
				END
			 
		    IF OBJECT_ID('tempdb..#ReqTestRecords') IS NOT NULL
				BEGIN
					DROP TABLE #ReqTestRecords
				END  

			IF EXISTS(SELECT 1 FROM RequirementMaster where RequirementID = @RequirementID and IsRemoteLocation =1)
			BEGIN
			  
			SELECT RM.RequirementId, 
						jm.JobTitleText, 
						Replace(dbo.usp_ClearHTMLTags(RM.RequirementJobDescription),'&nbsp;','') AS RequirementJobDescription, 
						SkillName  = 
						(Select STUFF( (Select DISTINCT ','+SkillName from SkillMaster SM with(NOLOCK) Where  charindex(' '+Rtrim(Ltrim(sm.Skillname))+',' , RM.RequirementJobDescription) > 1 or charindex(' '+Rtrim(Ltrim(sm.Skillname))+' ' , RM.RequirementJobDescription) > 1  for XML PATH('')),1,1,''))
						,'Remote,RT,USA,00000' as Location
					from RequirementMaster RM WITH(NOLOCK) 
					inner join JobTitleMaster JM with(NOLOCk) on jm.JobTitleID = Rm.JobTitleID 
					WHERE RM.RequirementID = @RequirementID;
			Return;
			END


			CREATE TABLE #tmpZip (ZIPCode VARCHAR(50),Latitude DECIMAL,Longitude	DECIMAL,Miles DECIMAL)
			--===========Find miles/distance from req to candidate. @zipcode lat long
			DECLARE @StartLatitude FLOAT, @StartLongitude FLOAT, @ZipCode NVARCHAR(20) = ''	, @JobtitleKeyword VARCHAR(2000);
			--===========================================
		 

			Select @ZipCode = ZM.ZIPCode, @StartLatitude = Latitude, @StartLongitude = Longitude  FROM [dbo].[RequirementLocation] RL WITH(NOLOCK) 
				INNER JOIN [dbo].[AddressMaster] AD WITH(NOLOCK) ON RL.AddressID = AD.AddressID
				INNER JOIN [dbo].[ZIPCodeMaster] ZM WITH(NOLOCK) ON ZM.ZIPCodeID = AD.ZIPCodeID
				WHERE RL.RequirementID = @RequirementID
 

			--=========================================
 
			DECLARE @GEO1 GEOGRAPHY
			--==================================================
			IF EXISTS (SELECT 1 FROM Zipcodemaster WITH (NOLOCK) WHERE ZipCode = @ZipCode) and  @StartLatitude is not null and @StartLongitude is not null
				BEGIN						
										
					SET @geo1= GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326)
					
					INSERT INTO #tmpZip(ZIPCode ,Latitude ,Longitude	,Miles)
					SELECT ZIPCode
					    ,Latitude
					    ,Longitude
					    ,ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) AS Miles  
					FROM ZIPCodeMaster  WITH(NOLOCK) 
						WHERE  ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= 20
				END
				ELSE 
				BEGIN

				    Select NULL asRequirementId, 
						  NULL JobTitleText,
						  NULL RequirementJobDescription,
						  NULL as SkillName,
						  NULL as Location
			
				    RETURN;
				END

			/*
			-------------- Make searching string from Rchilli ------------------ 
			IF EXISTS( Select 1 from RchilliSkillDetails RCL WITH(NOLOCK) INNER join RequirementMaster RM WITH(NOLOCK) ON RCL.JobTitleID = RM.JobTitleID Where SkillRequired is not null and RM.RequirementID = @RequirementID)
			 BEGIN
			 Select @RChillyStr = ',' + SkillRequired + ',' + SkillPrefered from RchilliSkillDetails RCL WITH(NOLOCK) INNER join RequirementMaster RM WITH(NOLOCK) ON RCL.JobTitleID = RM.JobTitleID Where SkillRequired is not null and RM.RequirementID = @RequirementID
			 END	
			 */
				SELECT * INTO #ReqTestRecords from 
				(
				SELECT RM.RequirementId, 
						jm.JobTitleText, 
						Replace(dbo.usp_ClearHTMLTags(RM.RequirementJobDescription),'&nbsp;','') AS RequirementJobDescription, 
						
						AD.CityName,
						AD.StateShortName,
						AD.ZIPCode,
						AD.CountryShortName as CountryName,
						SkillName  = 
						(Select STUFF( (Select DISTINCT ','+SkillName from SkillMaster SM with(NOLOCK) Where  charindex(' '+Rtrim(Ltrim(sm.Skillname))+',' , RM.RequirementJobDescription) > 1 or charindex(' '+Rtrim(Ltrim(sm.Skillname))+' ' , RM.RequirementJobDescription) > 1 and SkillName not in ('OR','1') for XML PATH('')),1,1,'')),KeyWordText
					from RequirementMaster RM WITH(NOLOCK) 
					inner join RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID = RM.RequirementID
					inner join [dbo].[Beta_vw_AddressDetail] AD WITH(NOLOCK) ON AD.AddressID = RL.AddressID
					inner join JobTitleMaster JM with(NOLOCk) on jm.JobTitleID = Rm.JobTitleID 
					LEFT JOIN JobTitleKeyWord JTW WITH(NOLOCK) ON JTW.JobTitleID = jm.JobTitleID
					WHERE RM.RequirementID = @RequirementID AND 
					   EXISTS(SELECT 1 FROM #tmpZip T WITH(NOLOCK) WHERE T.ZIPCode = AD.ZIPCode)
				
				UNION 
				SELECT top 1 RM.RequirementId, 
						jm.JobTitleText, 
						Replace(dbo.usp_ClearHTMLTags(RM.RequirementJobDescription),'&nbsp;','') AS RequirementJobDescription, 
						
						AD.CityName,
						AD.StateShortName,
						AD.ZIPCode,
						AD.CountryShortName as CountryName,
						SkillName  = 
						(Select STUFF( (Select DISTINCT ','+SkillName from SkillMaster SM with(NOLOCK) Where  charindex(' '+Rtrim(Ltrim(sm.Skillname))+',' , RM.RequirementJobDescription) > 1 or charindex(' '+Rtrim(Ltrim(sm.Skillname))+' ' , RM.RequirementJobDescription) > 1  and SkillName not in ('OR','1')  for XML PATH('')),1,1,'')),KeyWordText
					from RequirementMaster RM WITH(NOLOCK) 
					inner join RequirementOtherLocation RL WITH(NOLOCK) ON RL.RequirementID = RM.RequirementID
					inner join [dbo].[Beta_vw_AddressDetail] AD WITH(NOLOCK) ON AD.AddressID = RL.AddressID
					inner join JobTitleMaster JM with(NOLOCk) on jm.JobTitleID = Rm.JobTitleID 
					LEFT JOIN JobTitleKeyWord JTW WITH(NOLOCK) ON JTW.JobTitleID = jm.JobTitleID
					WHERE RM.RequirementID = @RequirementID AND 
					   EXISTS(SELECT 1 FROM #tmpZip T WITH(NOLOCK) WHERE T.ZIPCode = AD.ZIPCode)
					   ORDER BY RL.RequirementOtherLocationID DESC
					   )X
				
				--SELECT * FROM #tmpZip 
				Select RR.RequirementId, 
						JobTitleText, 
						RequirementJobDescription, 
						--CityName,
						--StateShortName, 
						--ZIPCode,
						--CountryName, 
						LTRIM(CONCAT(
						 CONCAT(
						  REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
						  RR.SkillName,',OR ',','),'OR,',','),',AND',','),'AND,',',')
						  ,' NOR ',''),' BUT ',''),' YET ',''),' SO ','') ,',',
						  REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE((Select top 1 RSS.SearchString from RequirementSearchString RSS WITH(NOLOCK) Where RSS.RequirementID = RR.RequirementID AND Userid != 1560 ),' OR ',','),' AND ',','),' NOR ',',')
						  ,')',''),'(',''),'"','')
						  ),
						  CASE WHEN Len(RS.MandatorySkill1)>0 and RS.MandatorySkill1 Is not null then ',' + RS.MandatorySkill1  ELSE '' END ,
						  CASE WHEN Len(RS.MandatorySkill2)>0 and RS.MandatorySkill2 Is not null then ',' + RS.MandatorySkill2 ELSE '' END ,
						  CASE WHEN Len(RS.MandatorySkill3)>0 and RS.MandatorySkill3 Is not null then ',' + RS.MandatorySkill3 ELSE '' END ,
						  CASE WHEN Len(RS.MandatorySkill4)>0 and RS.MandatorySkill4 Is not null then ',' + RS.MandatorySkill4 ELSE '' END ,
						  CASE WHEN Len(RR.KeyWordText)>1 and RR.KeyWordText Is not null then ',' + RR.KeyWordText ELSE '' END ,
						  CASE WHEN Len(@RChillyStr)>1 then ',' + @RChillyStr ELSE '' END 
						   )
						   )
						   as SkillName,
						CONCAT(CityName, ', ', StateShortName, ', ', CountryName, ', ', ZIPCode) Location
						 from #ReqTestRecords RR
						  LEFT JOIN RequirementSkill AS RS WITH(NOLOCK) ON RS.RequirementID = RR.RequirementID

				
        
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

