
CREATE PROCEDURE [Beta_usp_Requirement_Identical_AdvancedMatch] 
/*
	Author		:	Haresh Kyada
	Created date:	02/02/2018
	Description	:	Procedure is useful for Requirement, viceversa
	Parameters	:	Exec [Beta_usp_Requirement_Identical_AdvancedMatch] 1,1,1,1,20,'',0,''
*/
@RequirementID INT = null
,@AccountType INT=1 
,@CompanyID TINYINT=0
,@PageNo INT = 1
,@PageSize INT = 20
,@Zipcode VARCHAR(20) = NULL
,@Miles INT = 5 
,@Keywords VARCHAR(4000) = '""'
AS
BEGIN
	BEGIN TRY

		SET NOCOUNT ON

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize

		DECLARE @keyword_fire VARCHAR(5000) = ''
		DECLARE @HighLatitude FLOAT
		DECLARE @LowLatitude FLOAT
		DECLARE @HighLongitude FLOAT
		DECLARE @LowLongitude FLOAT
		DECLARE @StartLatitude FLOAT
		DECLARE @StartLongitude FLOAT
		DECLARE @LatitudeRange FLOAT
		DECLARE @LongitudeRange FLOAT
		
		IF OBJECT_ID('tempdb..#tbl') IS NOT NULL
			BEGIN
				DROP TABLE #tbl
			END
		IF @Keywords='' or @Keywords is NULL
			SET @Keywords='""'

		IF @Zipcode=''
			SET @Zipcode=NULL
		IF(@Zipcode IS NULL )
			BEGIN
			
				--SET @Zipcode=''
				SELECT @Zipcode=ZM.ZIPCode FROM RequirementLocation RL WITH(NOLOCK)
					INNER JOIN AddressMaster AM WITH(NOLOCK)
						ON AM.AddressID=RL.AddressID
					INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)
						ON ZM.ZIPCodeID=AM.ZIPCodeID
					WHERE RL.RequirementID=@RequirementID
				
			END
		IF @Miles=0 OR @Miles IS NULL
			BEGIN	
				SET @Miles=50
			END
		
		CREATE TABLE #tbl (
			ID INT identity(1,1) 
			,RequirementID INT
			,RequirementCode VARCHAR(100)
			,StatusName VARCHAR(50)
			,JobTitleText VARCHAR(200)
			)

		---Advanced search with section 0 and level 0
		IF @Zipcode <> '' and @Zipcode is not null
			BEGIN
			
				SELECT @StartLatitude = Latitude,@StartLongitude = Longitude
				FROM ZIPCodeMaster WITH(NOLOCK)
				WHERE ZipCode = @Zipcode
				
				

				SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)
				SET @LatitudeRange = @Miles / 69.045454545454545454545454545455
				SET @HighLatitude = @StartLatitude + Sqrt(@Miles * @Miles / 4766.8999155991)
				SET @LowLatitude = 2 * @StartLatitude - @HighLatitude
				SET @HighLongitude = (@StartLongitude + Sqrt(@Miles * @Miles / (4784.39411916406 * Cos(2 * @StartLatitude / 114.591559026165) * Cos(2 * @StartLatitude / 114.591559026165))))
				SET @LowLongitude = 2 * @StartLongitude - @HighLongitude							
			END
	

			INSERT INTO #tbl
			SELECT RM.RequirementID
				,RM.RequirementCode
				,SM.StatusName
				,JTM.JobTitleText				
			FROM RequirementMaster RM  WITH(NOLOCK) 
			INNER JOIN JobTitleMaster JTM  WITH(NOLOCK) 
				ON JTM.JobTitleID = RM.JobTitleID
			INNER JOIN RequirementLocation RL  WITH(NOLOCK) 
				ON RL.RequirementID = RM.RequirementID
			INNER JOIN AddressMaster AM  WITH(NOLOCK) 
				ON AM.AddressID = RL.AddressID
			INNER JOIN ZIPCodeMaster ZM  WITH(NOLOCK) 
				ON ZM.ZIPCodeID = AM.ZIPCodeID
			INNER JOIN RequirementStatusTxn RST  WITH(NOLOCK) 
				ON RST.RequirementID = RM.RequirementID
			INNER JOIN StatusMaster SM WITH(NOLOCK) 
				ON SM.StatusID = RST.StatusID
			LEFT OUTER JOIN RequirementDates RDS WITH(NOLOCK) 
				ON RDS.RequirementID = RM.RequirementID
			LEFT OUTER JOIN ClientMaster clm  WITH(NOLOCK) 
				ON rm.ClientID = clm.ClientID								
			WHERE clm.ClientAccountTypeID=@AccountType 
			AND	(
				(@Zipcode IS NOT NULL 	
					AND (
							ZM.Latitude BETWEEN @LowLatitude 
							AND @HighLatitude
						)
					AND (
							ZM.Longitude BETWEEN @LowLongitude
							AND @HighLongitude
						)
				) OR
				(
					(@Zipcode IS NULL and 1=1)
				)
				)
			AND(
				(@Keywords  IS NOT NULL 
				AND 
					(CONTAINS (
						(RM.RequirementJobDescription)
						, @Keywords 
						)
					OR
					CONTAINS (
						(jtm.JobTitleText)
						, @Keywords 
						)
					)

				)
				OR
				(
					(@Keywords IS NULL and 1=1)
				)
				)
			AND  RM.RequirementID <> @RequirementID
			ORDER BY RDS.CreatedDate DESC
		 
		Select tt.RequirementID
			,tt.RequirementCode
			,tt.StatusName
			,tt.JobTitleText
			,(SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
					INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE SS.ActionID = 1
					AND S.RequirementID = tt.RequirementID	
					AND NOT EXISTS(SELECT 1 FROM Selection WHERE RequirementID=@RequirementID and CandidateID=s.CandidateID )
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList WHERE CandidateID=s.CandidateID )
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_FlagCandidateList WHERE CandidateID=s.CandidateID )
				) AS Screening
			
			,(SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE S.RequirementID = tt.RequirementID 
					AND S.RequirementID<>@RequirementID
					AND SS.ActionID > 1
					AND SS.ActionID NOT IN (9,10)
				AND NOT EXISTS(SELECT 1 FROM Selection WHERE RequirementID=@RequirementID and CandidateID=S.CandidateID )
				AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList WHERE CandidateID=S.CandidateID )				
				AND NOT EXISTS(SELECT 1 FROM Beta_vw_FlagCandidateList WHERE CandidateID=S.CandidateID )
				) AS AfterScreening
			
			,(SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
					INNER JOIN SingleSelection SS WITH(NOLOCK) 
						ON SS.SelectionID = S.SelectionID
				WHERE S.RequirementID = tt.RequirementID
					AND NOT EXISTS(SELECT 1 FROM Selection WHERE RequirementID=@RequirementID and CandidateID=S.CandidateID )
					AND SS.ActionID IN (9)	
				) AS Rejected			
		
			,COUNT(1) OVER () TotalCount
		from #tbl tt
		ORDER BY tt.RequirementID DESC Offset @firstRecord ROWS
		FETCH NEXT @pageSize rows ONLY
		
		DROP TABLE #tbl

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

