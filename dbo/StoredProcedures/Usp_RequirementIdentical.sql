
CREATE PROCEDURE [Usp_RequirementIdentical] 
/*
			
			  Author:	Nikita
		Created date:	28th Aug 2015
		 Description:	Procedure is useful for 
						Requirement, viceversa
		  Parameters:	Exec [Usp_RequirementIdentical] 26001,1
		  
		  Exec [Usp_RequirementIdentical] 44856, 1, null, null,null		  
		  Exec [Usp_RequirementIdentical] 33645, 1, 75082, 7, '" Telecommunications Specialist"'
		  
*/
  @RequirementID INT = null
		,@AccountType INT=1 
		,@Zipcode VARCHAR(10) = NULL
		,@Miles INT = 5 
		,@keywords VARCHAR(4000) = null
AS
BEGIN
	BEGIN TRY

		SET NOCOUNT ON

		DECLARE @keyword_fire VARCHAR(8000) = ''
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
		
		if(@Zipcode is null)
		begin
			set @Zipcode=''
		end
		if(@keywords is null or @keywords='')
		begin
			set @keywords='""'
		end
		
		
		CREATE TABLE #tbl (
			ID INT identity(1,1) 
			,RequirementID INT
			,RequirementCode VARCHAR(100)
			,StatusName VARCHAR(50)
			,JobTitleText VARCHAR(200)
			,Section INT
			,Level INT		
			)

		
		INSERT INTO #tbl		
		SELECT RM.RequirementID
			,RM.RequirementCode
			,SMS.StatusName
			,JTM.JobTitleText
			,1
			,1
		FROM RequirementMaster RM WITH(NOLOCK)
		INNER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
		INNER JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = RL.AddressID
		INNER JOIN ZIPCodeMaster ZCM WITH(NOLOCK) ON ZCM.ZIPCodeID = AM.ZIPCodeID
		
		INNER JOIN RequirementMaster SimRM WITH(NOLOCK) 
			ON SimRM.ClientID = RM.ClientID AND SimRM.JobTitleID = RM.JobTitleID
		INNER JOIN RequirementLocation SimRL WITH(NOLOCK) 
			ON SimRM.RequirementID = SimRL.RequirementID
		INNER JOIN AddressMaster SimAM WITH(NOLOCK) 
			ON SimAM.AddressID = SimRL.AddressID
		INNER JOIN ZIPCodeMaster SimZCM WITH(NOLOCK) 
			ON SimZCM.ZIPCodeID = SimAM.ZIPCodeID	AND SimZCM.ZIPCodeID = ZCM.ZIPCodeID
		INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
		INNER JOIN StatusMaster SMS WITH(NOLOCK) ON SMS.StatusID = RST.StatusID
		INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID= SimRM.JobTitleID AND SimRM.JobTitleID = RM.JobTitleID 
		WHERE SimRM.RequirementID = @RequirementID
			AND RM.RequirementID <> @RequirementID

		Union 
			 --similir by JobTitle,Location
		SELECT RM.RequirementID
			,RM.RequirementCode
			,SMS.StatusName
			,JTM.JobTitleText
			,1
			,2
		FROM RequirementMaster RM WITH(NOLOCK)
		INNER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
		INNER JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = RL.AddressID
		INNER JOIN ZIPCodeMaster ZCM WITH(NOLOCK) ON ZCM.ZIPCodeID = AM.ZIPCodeID
		INNER JOIN RequirementMaster SimRM WITH(NOLOCK) ON SimRM.JobTitleID = RM.JobTitleID
		INNER JOIN RequirementLocation SimRL WITH(NOLOCK) ON SimRM.RequirementID = SimRL.RequirementID
		INNER JOIN AddressMaster SimAM WITH(NOLOCK) ON SimAM.AddressID = SimRL.AddressID
		INNER JOIN ZIPCodeMaster SimZCM WITH(NOLOCK) ON SimZCM.ZIPCodeID = SimAM.ZIPCodeID
			AND SimZCM.ZIPCodeID = ZCM.ZIPCodeID
		INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
		INNER JOIN StatusMaster SMS WITH(NOLOCK) ON SMS.StatusID = RST.StatusID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID= SimRM.JobTitleID AND SimRM.JobTitleID = RM.JobTitleID 
		WHERE SimRM.RequirementID = @RequirementID
			AND RM.RequirementID <> @RequirementID
		 


		IF ((SELECT count(0)
					FROM RequirementSearchString WITH(NOLOCK)
					WHERE RequirementID = @RequirementID) > 0)
		BEGIN
		
							
			if (Select COUNT(1) from  RequirementSearchString Where RequirementID = @RequirementID )=1	
			Begin	
				Select @keyword_fire = searchstring from  RequirementSearchString Where RequirementID = @RequirementID 
			END
			Else if (Select COUNT(1) from  RequirementSearchString Where RequirementID = @RequirementID )>1
			BEGIN
				--Select @keyword_fire =replace(replace( stuff((Replace(Replace((SELECT ') or ('+ searchstring  
				--FROM RequirementSearchString WITH(NOLOCK)
				--WHERE RequirementID = @RequirementID for xml path('')),'((','('),'))',')')),1,5,''), CHAR(147), CHAR(34)), CHAR(148), CHAR(34))
		
				Select  @keyword_fire=

					STUFF((SELECT distinct 'OR ' + '('+searchstring +')'
					 FROM RequirementSearchString
					WHERE RequirementID = @RequirementID
					AND searchstring not like '%is from SIMILAR Requirement%' --Remove this string from search to remove error - V.S.June 29,2017
					 FOR XML PATH(''), TYPE)
					.value('.','NVARCHAR(MAX)'),1,2,' ') 
			END			
			
			   IF @keyword_fire is null or @keyword_fire='' -- Fixed the error : Null or empty full-text predicate. - Haresh K.
				BEGIN
						SET @keyword_fire='""'
				END
			ELSE 
				BEGIN
					   SET @keyword_fire = @keywords
				END

			SELECT RequirementID
			INTO #tbl_keyword
			FROM RequirementMaster WITH(NOLOCK)
			WHERE CONTAINS (RequirementJobDescription
					,@keyword_fire
					)
					
			-- similir by JobTitle,Location,Keywords
		
			INSERT INTO #tbl
			SELECT RM.RequirementID
				,RM.RequirementCode
				,SMS.StatusName
				,JTM.JobTitleText
				,2
				,1
			FROM RequirementMaster RM WITH(NOLOCK)
			INNER JOIN #tbl_keyword T  ON T.RequirementID = RM.RequirementID
			INNER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID
			INNER JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = RL.AddressID
			INNER JOIN ZIPCodeMaster ZCM WITH(NOLOCK) ON ZCM.ZIPCodeID = AM.ZIPCodeID
			INNER JOIN RequirementMaster SimRM WITH(NOLOCK) ON SimRM.ClientID = RM.ClientID
				AND SimRM.JobTitleID = RM.JobTitleID
			INNER JOIN RequirementLocation SimRL WITH(NOLOCK) ON SimRM.RequirementID = SimRL.RequirementID
			INNER JOIN AddressMaster SimAM WITH(NOLOCK) ON SimAM.AddressID = SimRL.AddressID
			INNER JOIN ZIPCodeMaster SimZCM WITH(NOLOCK) ON SimZCM.ZIPCodeID = SimAM.ZIPCodeID
				AND SimZCM.ZIPCodeID = ZCM.ZIPCodeID
			INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
			INNER JOIN StatusMaster SMS WITH(NOLOCK) ON SMS.StatusID = RST.StatusID
					INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID= SimRM.JobTitleID AND SimRM.JobTitleID = RM.JobTitleID 
			WHERE SimRM.RequirementID = @RequirementID
				AND RM.RequirementID <> @RequirementID

			Union 
			-- similir by Keywords
			SELECT RM.RequirementID
				,RM.RequirementCode
				,SMS.StatusName
				,JTM.JobTitleText
				,2
				,2
			FROM RequirementMaster RM WITH(NOLOCK)
			INNER JOIN #tbl_keyword T  ON T.RequirementID = RM.RequirementID
			INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
			INNER JOIN StatusMaster SMS WITH(NOLOCK) ON SMS.StatusID = RST.StatusID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID= RM.JobTitleID 
			WHERE  RM.RequirementID <> @RequirementID
					
			DROP TABLE #tbl_keyword
		END


		; with CTEForDuplicateDel
		as(
			Select ROW_NUMBER() Over(Partition by RequirementID order by ID) RN, ID 
			From  #tbl
		)
		Delete From #tbl where ID in (Select id from CTEForDuplicateDel  Where RN > 1)
		 
		
	
	---Advanced search with section 0 and level 0
	IF @Zipcode <> '' and @Zipcode is not null
	BEGIN
		
		SELECT @StartLatitude = Latitude
			,@StartLongitude = Longitude
		FROM ZIPCodeMaster WITH(NOLOCK)
		WHERE ZipCode = @Zipcode

		--SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)
		--SET @LatitudeRange = @Miles / 69.045454545454545454545454545455
		--SET @LowLatitude = @StartLatitude - @LatitudeRange
		--SET @HighLatitude = @StartLatitude + @LatitudeRange
		--SET @LowLongitude = @StartLongitude - @LongitudeRange
		--SET @HighLongitude = @StartLongitude + @LongitudeRange
		
			SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)
			SET @LatitudeRange = @Miles / 69.045454545454545454545454545455
			SET @HighLatitude = @StartLatitude + Sqrt(@Miles * @Miles / 4766.8999155991)
			SET @LowLatitude = 2 * @StartLatitude - @HighLatitude
			SET @HighLongitude = (@StartLongitude + Sqrt(@Miles * @Miles / (4784.39411916406 * Cos(2 * @StartLatitude / 114.591559026165) * Cos(2 * @StartLatitude / 114.591559026165))))
			SET @LowLongitude = 2 * @StartLongitude - @HighLongitude							
	END
	

	
		
			insert into #tbl
			SELECT 
				RM.RequirementID
				,RM.RequirementCode
				,SM.StatusName
				,JTM.JobTitleText
				,0 AS Section
				,0 AS [Level]				
		FROM RequirementMaster RM  WITH(NOLOCK) 
		INNER JOIN JobTitleMaster JTM  WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
		INNER JOIN RequirementLocation RL  WITH(NOLOCK) ON RL.RequirementID = RM.RequirementID
		INNER JOIN AddressMaster AM  WITH(NOLOCK) ON AM.AddressID = RL.AddressID
		INNER JOIN ZIPCodeMaster ZM  WITH(NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
		INNER JOIN RequirementStatusTxn RST  WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
		INNER JOIN StatusMaster SM WITH(NOLOCK)  ON SM.StatusID = RST.StatusID
		LEFT OUTER JOIN RequirementDates RDS WITH(NOLOCK)  ON RDS.RequirementID = RM.RequirementID
		LEFT OUTER JOIN ClientMaster clm  WITH(NOLOCK) ON rm.ClientID = clm.ClientID								
		WHERE clm.ClientAccountTypeID=@AccountType 
		AND	(
				(@Zipcode <> '' 	
					AND (
							ZM.Latitude BETWEEN @LowLatitude 
							AND @HighLatitude
						)
					AND (
							ZM.Longitude BETWEEN @LowLongitude
							AND @HighLongitude
						)
				) or
				(
					(@Zipcode = '') and(1=1)
				)
			)

		and(
			(@keywords <> ''
				AND 
					(CONTAINS (
						(RM.RequirementJobDescription)
						, @keywords 
						)
					or
					CONTAINS (
						(jtm.JobTitleText)
						, @keywords 
						)
					)

			)
				OR
				(
					(@keywords = '') and(1=1)
				)
			)
		and  RM.RequirementID <> @RequirementID
		ORDER BY RDS.CreatedDate DESC
		





---End of advanced search
---Final selection and return query result
		
		 
		

		 
		Select * 
		,(SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE SS.ActionID = 1
					AND S.RequirementID = tt.RequirementID					
					And not exists(Select 1 from vw_HiredCandidateList where CandidateID=s.CandidateID )
					And not exists(Select 1 from vw_FlagCandidateList where CandidateID=s.CandidateID )
				) AS Screening
			,(
				SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				--left outer join EmailToCandidateTxn ECT WITH(NOLOCK) ON ECT.CandidateID = S.CandidateID
				--left outer join EmailToCandidate ETC WITH(NOLOCK) ON ETC.EmailToCandidateID = ECT.EmailToCandidateID
				WHERE S.RequirementID = tt.RequirementID
					AND SS.ActionID > 1
					AND SS.ActionID NOT IN (
						9
						,10
						)
					--and etc.EmailToCandidateID is null	
					And not exists(Select 1 from vw_HiredCandidateList where CandidateID=s.CandidateID )				
					And not exists(Select 1 from vw_FlagCandidateList where CandidateID=s.CandidateID )
				) AS AfterScreening
		,(
				SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE S.RequirementID = tt.RequirementID
					AND SS.ActionID IN (9)	
				) AS Rejected
		from #tbl tt
		
		
		
		drop TABLE #tbl

--		--end of query return result

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

