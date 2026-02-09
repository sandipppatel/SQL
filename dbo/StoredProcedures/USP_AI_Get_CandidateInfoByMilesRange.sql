CREATE PROCEDURE [USP_AI_Get_CandidateInfoByMilesRange]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 22-02-2023
-- Description : Insert/update Candidate ResumeInfo for AI team 
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
--1)      Sunil Jadhav         12 April 2023           Arties Updates                Candidate Search by miles ,skills,Jobtittle etc
--2)      Sunil Jadhav         01 May 2023             Arties Updates                 miles column adddition in result 
--3)      Sunil Jadhav         14 June 2023            Arties Updates                 Remote location final result update
-- =============================================

--DECLARE
@ZipCode				CHAR(11)		=NULL,
@Miles					INT				= 30,
@minexperience			INT				= 0,
@maxexperience			INT				= 0,
@JobTitle				NVARCHAR (500)	= NULL,--'lab researcher phlebotomisti',
@CountryID				INT				= 1,		
@PrimaryCategoryID		INT				= 1,
@SecondaryCategoryID	INT				= 2,--2,
@TertiaryCategoryID		INT				= 8,--8,
@RemoteLocation         BIT             = 1,
@Skills                 NVARCHAR (200)	=NULL--testing, pharmaceutical, medicine'

AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		IF @Skills is null OR @Skills = ''
		BEGIN
			SET @Skills = '""';
		END
		IF @JobTitle is null OR @JobTitle = ''
		BEGIN
			SET @JobTitle = '""';
		END
		Select @JobTitle = dbo.[udf_ProperStringforFullTextSearch](@JobTitle)
		SELECT @Skills   =  dbo.[udf_ProperStringforFullTextSearch](@Skills)

		--select @JobTitle
		IF OBJECT_ID('TEMPDB.DBO.#CandidateIDs') IS NOT NULL
		BEGIN
			DROP TABLE DBO.#CandidateIDs;
		END

		IF OBJECT_ID('TEMPDB.DBO.#FinalCandidateIDs') IS NOT NULL
		BEGIN
			DROP TABLE DBO.#FinalCandidateIDs;
		END
		IF OBJECT_ID('TEMPDB.DBO.#ExpCandidateIDs') IS NOT NULL
		BEGIN
			DROP TABLE DBO.#ExpCandidateIDs;
		END
		-----------LableID  --> 1 = Zipcode, 2 = Experience, 3 = Jobtitle, 4 = Category, 5 = Skill, 6 = Remote 
		CREATE TABLE DBO.#CandidateIDs(ID INT identity(1,1) PRIMARY KEY, CandidateID INT, LableID INT)
		CREATE TABLE DBO.#FinalCandidateIDs(ID INT identity(1,1) PRIMARY KEY, CandidateID INT, LableID INT)
		CREATE TABLE DBO.#ExpCandidateIDs(ID INT identity(1,1) PRIMARY KEY, CandidateID INT, )
		DECLARE @cnt int  = 0
		DECLARE @GEO1 GEOGRAPHY

		------------ Filter By  @Zipcode ---------------------------------
  		IF ( @ZipCode <> '' and @ZipCode <> '0'  and 	@ZipCode IS NOT NULL)
		BEGIN
			DECLARE @StartLatitude FLOAT
  			DECLARE @StartLongitude FLOAT
			SELECT @StartLatitude = Latitude, @StartLongitude = Longitude
  				FROM Zipcodemaster ZM WITH (NOLOCK)
				INNER JOIN CityMaster CM WITH(NOLOCK)
					ON CM.CityID=ZM.CityID
				INNER JOIN StateMaster SM WITH(NOLOCK)
					ON SM.StateID=CM.StateID  							
  				WHERE ZipCode = @Zipcode
						AND ((@CountryID > 0 and SM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1)) 

			IF @StartLatitude is not null AND @StartLatitude <> 0 and @Miles > 0
			BEGIN
  				SET @geo1= CASE WHEN @StartLatitude IS NOT NULL THEN GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326) ELSE NULL END
				--SELECT 'Filter By @geo1'
				
				INSERT INTO dbo.#CandidateIDs(CandidateID,LableID)
  				SELECT  CandidateID,1
  						FROM CandidateContactTxn CM WITH (NOLOCK)  
  							INNER JOIN AddressMaster AM WITH (NOLOCK) 
  								ON AM.AddressID=CM.AddressID
  							INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK) 
  								ON  ZM.ZIPCodeID=AM.ZIPCodeID
  							WHERE ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= @MILES
							AND  NOT EXISTS (Select 1 from CandidateFlag CF WITH (NOLOCK)  
  									WHERE CF.FlagID IN (2,4,8,11,14) AND CF.CandidateID=CM.CandidateID
  									);
				SET @cnt = @cnt + 1;
			END
			ELSE
			BEGIN
				--SELECT 'Filter By @zipcode'
				INSERT INTO dbo.#CandidateIDs(CandidateID,LableID)
				SELECT  CandidateID,1
  					FROM CandidateContactTxn CM WITH (NOLOCK)  
  					INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID=CM.AddressID
					INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK) ON  ZM.ZIPCodeID=AM.ZIPCodeID
					INNER JOIN CityMaster CTM WITH(NOLOCK) ON CTM.CityID=ZM.CityID
					INNER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID=CTM.StateID
  					WHERE ZM.ZipCode = @Zipcode
								AND ((@CountryID > 0 and SM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1)) 
								AND  NOT EXISTS (Select 1 from CandidateFlag CF WITH (NOLOCK)  
  									WHERE CF.FlagID IN (2,4,8,11,14) AND CF.CandidateID=CM.CandidateID
  									);
				SET @cnt = @cnt + 1;
			END
		END


		
		----------- Filter By @JobTitle ---------------------------
		IF @JobTitle <> '""'
		BEGIN 
			--Select 'Filter By @JobTitle'
			INSERT INTO DBO.#FinalCandidateIDs(CandidateID,LableID)
			SELECT cand.CandidateID, 3  
			FROM dbo.CandidateMaster cand WITH (NOLOCK) 
				  LEFT JOIN dbo.CandidateResume cr WITH (NOLOCK) ON cr.CandidateID = cand.CandidateID
				  LEFT JOIN dbo.ResumeExperiences re WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
				  LEFT OUTER JOIN dbo.ExperienceDetail ed WITH (NOLOCK) ON ed.ExperiencesID = re.ExperiencesID
				  LEFT OUTER JOIN dbo.ExperienceJobTitle ejt WITH (NOLOCK) ON ejt.ExperienceDetailID = ed.ExperienceDetailID
				  LEFT OUTER JOIN dbo.JobTitleMaster jm WITH (NOLOCK) ON jm.JobTitleID = ejt.JobTitleID
			WHERE CONTAINS (JM.JobTitleText, @JobTitle)	
				AND EXISTS(Select 1 from #CandidateIDs t WITH(NOLOCK) WHERE t.CandidateID = cand.CandidateID)
			SET @cnt = @cnt + 1;
		END
		----------- Filter By @Skills  ---------------------------
		IF @Skills <> '""'
		BEGIN 
			--SELECT 'Filter By @Skills'
			INSERT INTO DBO.#FinalCandidateIDs(CandidateID,LableID)
			SELECT DISTINCT CR.CandidateID , 5
  					FROM SkillMaster SM WITH (NOLOCK)
  						INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID
  						INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
  						INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
  					WHERE CONTAINS((sm.SkillName), @Skills)
							AND EXISTS(Select 1 from #CandidateIDs t WITH(NOLOCK) WHERE t.CandidateID = cr.CandidateID)

					
			SET @cnt = @cnt + 1;
		END
		----------- Filter By @minexperience  ---------------------------
		IF @maxexperience > 0
		BEGIN 
			--SELECT 'Filter By @minexperience'

				;WITH CTE AS (SELECT DISTINCT   CR.CandidateID,
				      ROW_NUMBER() OVER (PARTITION BY CR.CandidateID ORDER BY CR.CandidateID ) row_num             
  					FROM ExperienceDetail ed WITH(NOLOCK)
  						INNER JOIN ResumeExperiences RS WITH(NOLOCK) ON rs.ExperiencesID=ed.ExperiencesID
  						INNER JOIN CandidateResume cr WITH(NOLOCK) ON cr.ResumeID=rs.ResumeID
  							WHERE   ed.TotalYears >= @minexperience
  										    AND ed.TotalYears <= @maxexperience
							AND EXISTS(Select 1 from #CandidateIDs t WITH(NOLOCK) WHERE t.CandidateID = cr.CandidateID)
							)
								INSERT INTO DBO.#ExpCandidateIDs(CandidateID)	
							SELECT CTE.CandidateID FROM CTE 
							WHERE row_num = 1
  								     
			SET @cnt = @cnt + 1;
		END
		
		------------ Filter By @PrimaryCategoryID ---------------------------------
 		IF @PrimaryCategoryID > 0 
		BEGIN
				--SELECT 'Filter By @PrimaryCategoryID'
			INSERT INTO dbo.#FinalCandidateIDs(CandidateID,LableID)
			Select CC.CandidateID,4  FROM CandidateCategory CC WITH (NOLOCK) 
					WHERE CC.PrimaryCategoryID = @PrimaryCategoryID  
							AND EXISTS(Select 1 from #CandidateIDs t WITH(NOLOCK) WHERE t.CandidateID = cc.CandidateID)
					Order by CandidateCategoryID desc
			SET @cnt = @cnt + 1;
		END
		------------ Filter By @SecondaryCategoryID ---------------------------------
 		IF @SecondaryCategoryID > 0 
		BEGIN
				--SELECT 'Filter By @SecondaryCategoryID'
			INSERT INTO dbo.#FinalCandidateIDs(CandidateID,LableID)
			Select   CC.CandidateID,4  FROM CandidateCategory CC WITH (NOLOCK) 
					WHERE CC.SecondaryCategoryID = @SecondaryCategoryID
							AND EXISTS(Select 1 from #CandidateIDs t WITH(NOLOCK) WHERE t.CandidateID = cc.CandidateID)
					Order by CandidateCategoryID desc
			SET @cnt = @cnt + 1;
		END
		------------ Filter By @TertiaryCategoryID ---------------------------------
 		IF @TertiaryCategoryID > 0 
		BEGIN
				--SELECT 'Filter By @TertiaryCategoryID'
			INSERT INTO dbo.#FinalCandidateIDs(CandidateID,LableID)
			Select CC.CandidateID,4 FROM CandidateCategory CC WITH (NOLOCK) 
					WHERE CC.TertiaryCategoryID = @TertiaryCategoryID  
							AND EXISTS(Select 1 from #CandidateIDs t WITH(NOLOCK) WHERE t.CandidateID = cc.CandidateID)
					Order by CandidateCategoryID desc
			SET @cnt = @cnt + 1;
		END


 
			SELECT DISTINCT
				CAD.CandidateID,
				AD.Zipcode, 
				CAD.CreatedDate,
				CAD.Relocation,
				CityName,
				StateName,---Zipcode,
				JobTitleText = (Select Stuff((SELECT ', ' + JM.JobTitleText
				FROM  dbo.CandidateResume cr1 WITH (NOLOCK)  
					  LEFT JOIN dbo.ResumeExperiences re WITH (NOLOCK) ON RE.ResumeID = CR1.ResumeID
					  LEFT OUTER JOIN dbo.ExperienceDetail ed WITH (NOLOCK) ON ed.ExperiencesID = re.ExperiencesID
					  LEFT OUTER JOIN dbo.ExperienceJobTitle ejt WITH (NOLOCK) ON ejt.ExperienceDetailID = ed.ExperienceDetailID
					  LEFT OUTER JOIN dbo.JobTitleMaster jm WITH (NOLOCK) ON jm.JobTitleID = ejt.JobTitleID
					  WHERE cr1.CandidateID = CAD.CandidateID for xml path('')),1,1,'')),
				CC.PrimaryCategoryID, 
				CC.SecondaryCategoryID,
				CC.TertiaryCategoryID, 
				TotalYears = (Select Stuff((Select ', ' + CAST(ed.TotalYears as varchar(10)) FROM ExperienceDetail ed WITH(NOLOCK)
  						INNER JOIN ResumeExperiences RS WITH(NOLOCK) ON rs.ExperiencesID=ed.ExperiencesID
  						INNER JOIN CandidateResume cr2 WITH(NOLOCK) ON cr2.ResumeID = rs.ResumeID
  							WHERE cr2.CandidateID = CAD.CandidateID for xml path('') ),1,1,'')),
				Lable = (SELECT STUFF( (Select ', ' + CASE 
					--WHEN LableID = 1  THEN 'Zipcode'
					--WHEN LableID = 2  THEN 'Experience'
					WHEN LableID = 3  THEN 'JobTitle'
					WHEN LableID = 4  THEN 'Category'
					WHEN LableID = 5  THEN 'Skill'
					--WHEN LableID = 6  THEN 'Remote'
				END from dbo.#FinalCandidateIDs x WITH(NOLOCK) WHERE x.CandidateID = cad.CandidateID FOR XML PATH('') ),1,1,''))
				,
				 --AD.Latitude,
				 --AD.Longitude,
				  ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(AD.Latitude,0),ISNULL(AD.Longitude,0), 4326)))/ 1609.344, 2) as Miles		
			 FROM CandidateMaster CAD WITH (NOLOCK)
						LEFT JOIN CandidateCategory CC WITH (NOLOCK) ON CAD.CandidateID = CC.CandidateID 
						LEFT JOIN dbo.CandidateContactTxn cct WITH (NOLOCK) ON CCT.CandidateID = CAD.CandidateID
						LEFT JOIN dbo.Beta_vw_AddressDetail AD ON AD.AddressID = cct.AddressID
				WHERE EXISTS(Select 1 from dbo.#FinalCandidateIDs x WITH(NOLOCK) WHERE x.CandidateID = cad.CandidateID ) 
				AND ((@maxexperience > 0 AND EXISTS(Select 1 from  dbo.#ExpCandidateIDs y WITH(NOLOCK) WHERE y.CandidateID = cad.CandidateID )) 
						OR (@maxexperience = 0 AND 1 = 1))
				AND NOT EXISTS (Select 1 from CandidateFlag CF WITH (NOLOCK) WHERE CF.FlagID IN (8,11,14) AND CF.CandidateID=CAD.CandidateID)
				AND NOT Exists(Select 1 from [dbo].[ClientHiringManagerMaster] h WITH(NOLOCK) Where h.Email  = CAD.Email)
				AND NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CAD.CandidateID)
				AND ((@RemoteLocation > 0 AND EXISTS(Select 1 from CandidatePreferedLocationTxn CPL WITH(NOLOCK)  
				INNER JOIN #FinalCandidateIDs FC WITH(NOLOCK) ON CPL.CandidateID = FC.CandidateID
					Where CPL.CandidateJobLocationID = 1 ))--AND CPL.CandidateID = cad.CandidateID )) 
						OR (@RemoteLocation = 0 AND 1 = 1))
						AND CAST(CAD.CreatedDate as DATE) >=        CAST(DAteadd(yy, -1, GEtdate()) as DATE)
			Order by CAD.CandidateID desc
	 

		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

--select * from #FinalCandidateIDs

GO

