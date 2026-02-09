





CREATE PROCEDURE [Beta_usp_CareerPage_Requirement] 
/*
	Author		:	Haresh 
	Created date:	28-Aug-2014
	Description	:	List Of open requirement to display in career.rangam.com
 	Parameters	:	EXEC	 [dbo].[Usp_CareerPage_Requirement]
							@PageNo = 1,
							@PageSize = 100,
							@Keywords = NULL,
							@CityIDs = NULL,
							@StateIDs = NULL,
							@CategoryID = NULL,
							@CandidateID =0,
							@ZipCode = NULL,
							@Miles = 0

*/
  	@PageNo INT = 1
	,@PageSize INT = 20
	,@Keywords NVARCHAR(500) = NULL
	--,@JobTitle NVARCHAR(500) = NULL
	--,@Location NVARCHAR(500) = NULL
	,@CityIDs VARCHAR(200) = NULL
	,@StateIDs VARCHAR(200) = NULL
	--,@JobWithinDay INT = 0
	,@CategoryID VARCHAR(200) = 0	
	,@CandidateID int=0
	,@ZipCode CHAR(11) = NULL
	,@Miles INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		--SET @Keywords = '"' + @Keywords + '"'
		--SET @JobTitle = '"' + @JobTitle + '"'
		--SET @Location = '"' + @Location + '"'

		DECLARE @FirstRec INT, @SCNT int = 1, @IsZipCode INT = 0
			

		SELECT @FirstRec = (@PageNo - 1) * @PageSize 

		DECLARE @HighLatitude FLOAT
		DECLARE @LowLatitude FLOAT
		DECLARE @HighLongitude FLOAT
		DECLARE @LowLongitude FLOAT
		DECLARE @StartLatitude FLOAT
		DECLARE @StartLongitude FLOAT
		DECLARE @LatitudeRange FLOAT
		DECLARE @LongitudeRange FLOAT

		IF (@Zipcode <> 0 AND @Zipcode <> '' AND @ZipCode IS NOT NULL)
		BEGIN
			--PRINT @Zipcode
			SET @IsZipCode = 1

			IF (@Miles = '' OR @Miles IS NULL)
				SET @Miles = 10

			SELECT @StartLatitude = Latitude
  				  ,@StartLongitude = Longitude
			FROM Zipcodemaster WITH (NOLOCK)
			WHERE ZipCode = @Zipcode

			SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)
			SET @LatitudeRange = @Miles / 69.045454545454545454545454545455
			SET @HighLatitude = @StartLatitude + Sqrt(@Miles * @Miles / 4766.8999155991)
			SET @LowLatitude = 2 * @StartLatitude - @HighLatitude
			SET @HighLongitude = (@StartLongitude + Sqrt(@Miles * @Miles / (4784.39411916406 * Cos(2 * @StartLatitude / 114.591559026165) * Cos(2 * @StartLatitude / 114.591559026165))))
			SET @LowLongitude = 2 * @StartLongitude - @HighLongitude
		END




		Create Table #BasicSearchRequirement (RequirementID int)
		create table #TempRequirementIDs (RequirementID int)
		--==========================================================
		--Main Result based on created Date and Requirement Status
		--==========================================================
		
		---- FIRST INSERT ALL OPEN REQUIREMENT 
		---- REQ STATUS OPEN AND OPEN/SLOT OVER - ADDED BY NEHAL T - 05/11/2017

		Insert into #BasicSearchRequirement
			SELECT RequirementID
			FROM RequirementStatusTxn WITH(NOLOCK)
			WHERE StatusID IN (1,11)

			Union all

			SELECT RST.RequirementID ---, RD.ModifiedDate, rm.CreatedDate
			FROM RequirementStatusTxn RST WITH(NOLOCK) 
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
				INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
			WHERE ((StatusID = 6 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE())) OR 
			(StatusID = 10 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -10, GETDATE())))
			 


		--if @JobWithinDay is not null and @JobWithinDay <> 0
		--BEGIN
		--		Insert into #BasicSearchRequirement
		--		SELECT RM.RequirementID
		--			FROM RequirementMaster RM WITH(NOLOCK)
		--				INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
		--				INNER JOIN RequirementStatusTxn RSS WITH(NOLOCK) ON RSS.RequirementID = RM.RequirementID
		--			WHERE RD.CreatedDate >= DATEADD(day, - @JobWithinDay, GETDATE())
		--				 AND StatusID = 1
		--	set @SCNT = @SCNT+1
		--END
	
		--==========================================================
		--==========================================================
		--by Category
		--==========================================================
		IF @CategoryID IS NOT NULL and @CategoryID <> ''
		--IF @CategoryID <> 0 
		BEGIN
			print 'CategoryID not null'
			INSERT INTO #BasicSearchRequirement
			
			SELECT DISTINCT RM.RequirementID
			FROM RequirementMaster RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			WHERE CategoryID  IN (Select Data from dbo.Split(@CategoryID,','))
			set @SCNT = @SCNT+1		
		END


		 


		--==========================================================
		--==========================================================
		--By Location
		--==========================================================
		IF @CityIDs IS NOT NULL and @CityIDs<>'' OR @StateIDs IS NOT NULL and @StateIDs<>''
		BEGIN
			INSERT #BasicSearchRequirement

			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			LEFT OUTER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
			LEFT OUTER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID
			LEFT OUTER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
			LEFT OUTER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID
			LEFT OUTER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID
			Where CM.CityID in (Select DATA from DBO.Split(@CityIDs,','))
			 or SM.StateID in (Select DATA from DBO.Split(@StateIDs,','))
				--CONTAINS(CM.CityName,@Location)
				--OR CONTAINS(SM.StateName,@Location)
			

			set @SCNT = @SCNT+1
		END
		--==========================================================
		--==========================================================
		--By Location
		--==========================================================
		--IF @StateIDs IS NOT NULL and @StateIDs<>''
		--BEGIN
		--	INSERT #BasicSearchRequirement

		--	SELECT DISTINCT RM.RequirementID
		--	FROM RequirementMASter RM WITH(NOLOCK)
		--	INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
		--	LEFT OUTER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
		--	LEFT OUTER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID
		--	LEFT OUTER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
		--	LEFT OUTER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID
		--	LEFT OUTER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID
		--	Where SM.StateID in (Select DATA from DBO.Split(@StateIDs,','))
			 
		--	set @SCNT = @SCNT+1
		--END

		--==========================================================
		--==========================================================
		--By Zipcode with given mile within a redius
		--==========================================================
		IF @IsZipCode = 1
		BEGIN
			INSERT #BasicSearchRequirement

			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			LEFT OUTER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
			LEFT OUTER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID
			LEFT OUTER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
			LEFT OUTER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID
			LEFT OUTER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID
			Where  
			zcm.Longitude BETWEEN @LowLongitude
							AND @HighLongitude
						AND ZCM.Latitude BETWEEN @LowLatitude
							AND @HighLatitude

			set @SCNT = @SCNT+1
		END


		--==========================================================
		--==========================================================
		--By Jobtitle and Keywords
		--==========================================================
		IF @Keywords IS NOT NULL and @Keywords<>''
		BEGIN
			INSERT #BasicSearchRequirement
			
			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			LEFT OUTER JOIN JobTitleMASter JT WITH(NOLOCK) ON RM.JobTitleID = JT.JobTitleID
			WHERE CONTAINS(JT.JobTitleText,@Keywords)
			
			Union 
			
			SELECT DISTINCT RM.RequirementID
			FROM RequirementMASter RM WITH(NOLOCK)
			INNER JOIN #BasicSearchRequirement RT ON RM.RequirementID = RT.RequirementID
			LEFT OUTER JOIN JobTitleMASter JT WITH(NOLOCK) ON RM.JobTitleID = JT.JobTitleID
			WHERE CONTAINS(RM.RequirementJobDescription,@Keywords)
					 						 	
			set @SCNT = @SCNT+1
		END;


		--==========================================================
		--==========================================================
		--Final Compare
		--==========================================================
		;with CTE as(
 			Select  row_number() over(partition by RequirementID  Order by  RequirementID) RN, RequirementID
			from #BasicSearchRequirement
		)

		insert into #TempRequirementIDs			
		Select  CTE.RequirementID from CTE  where RN=@SCNT
		
		select	RM.RequirementID
		,RM.RequirementCode
		,AM.CityName
		,AM.StateShortName
		,AM.ZIPCode
		,AM.BaseAddress
		,AM.MainAddress
		,JT.JobTitleText
		,RD.CreatedDate
		,RM.RequirementOpenDate
		,RM.RequirementDuration
		,RR.BillRateFromClient 
		,RR.PayRateToCandidate
		,RM.RequirementCloseTentativeDate
		,RM.RequirementJobDescription
		,S.SelectionID
		,COUNT(RM.RequirementID) Over() as TotalCount
		FROM #TempRequirementIDs bsm 
			INNER JOIN RequirementMASter RM WITH (NOLOCK) on bsm.RequirementID=rm.RequirementID
			LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
			LEFT OUTER JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
			LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
			LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID      
			LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID      
			LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID and S.CandidateID=@CandidateID     
				 
		ORDER BY bsm.RequirementID DESC
		OFFSET @FirstRec ROWS  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE);
			
	--drop table
		drop Table #BasicSearchRequirement
		drop Table #TempRequirementIDs
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

