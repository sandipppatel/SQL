

CREATE PROCEDURE [Beta_usp_Requirement_Identical_SimillarMatch] 
/*
	Author		:	Haresh Kyada
	Created date:	04/02/2018
	Description	:	Procedure is useful for Requirement, viceversa
	Parameters	:	Exec [usp_Requirement_Identical_SimillarMatch] 44856, 1, 1		  
*/
@RequirementID INT = null
,@AccountType INT=1 
,@CompanyID TINYINT=0
,@PageNo INT = 1
,@PageSize INT = 20
AS
BEGIN
	BEGIN TRY

		SET NOCOUNT ON
		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize

		DECLARE @keyword_fire VARCHAR(5000) = ''
		
		IF OBJECT_ID('tempdb..#tbl') IS NOT NULL
			BEGIN
				DROP TABLE #tbl
			END
		
		
		CREATE TABLE #tbl (
			ID INT identity(1,1) 
			,RequirementID INT
			,RequirementCode VARCHAR(100)
			,StatusName VARCHAR(50)
			,JobTitleText VARCHAR(200)				
			)

		
		IF ((SELECT count(0)
					FROM RequirementSearchString WITH(NOLOCK)
					WHERE RequirementID = @RequirementID) > 0)
			BEGIN
				IF (SELECT COUNT(1) FROM  RequirementSearchString WITH (NOLOCK) WHERE RequirementID = @RequirementID )=1	
					BEGIN	
						SELECT @keyword_fire = searchstring FROM  RequirementSearchString WITH(NOLOCK) WHERE RequirementID = @RequirementID 
					END
				ELSE IF (SELECT COUNT(1) FROM  RequirementSearchString WITH(NOLOCK) WHERE RequirementID = @RequirementID )>1
					BEGIN
						SELECT  @keyword_fire=
							STUFF((SELECT 'OR ' + '('+searchstring +')'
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

				SELECT RequirementID
				INTO #tbl_keyword
				FROM RequirementMaster WITH(NOLOCK)
				WHERE CONTAINS (RequirementJobDescription,@keyword_fire)
					
			-- similir by JobTitle,Location,Keywords
				INSERT INTO #tbl
				SELECT RM.RequirementID
					,RM.RequirementCode
					,SMS.StatusName
					,JTM.JobTitleText					
				FROM RequirementMaster RM WITH(NOLOCK)
				INNER JOIN #tbl_keyword T  
					ON T.RequirementID = RM.RequirementID
				INNER JOIN RequirementLocation RL WITH(NOLOCK) 
					ON RM.RequirementID = RL.RequirementID
				INNER JOIN AddressMaster AM WITH(NOLOCK) 
					ON AM.AddressID = RL.AddressID
				INNER JOIN ZIPCodeMaster ZCM WITH(NOLOCK) 
					ON ZCM.ZIPCodeID = AM.ZIPCodeID
				INNER JOIN RequirementMaster SimRM WITH(NOLOCK) 
					ON SimRM.JobTitleID = RM.JobTitleID
				INNER JOIN RequirementLocation SimRL WITH(NOLOCK) 
					ON SimRM.RequirementID = SimRL.RequirementID
				INNER JOIN AddressMaster SimAM WITH(NOLOCK) 
					ON SimAM.AddressID = SimRL.AddressID
				INNER JOIN ZIPCodeMaster SimZCM WITH(NOLOCK) 
					ON SimZCM.ZIPCodeID = SimAM.ZIPCodeID 
						AND SimZCM.ZIPCodeID = ZCM.ZIPCodeID
				INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) 
					ON RST.RequirementID = RM.RequirementID
				INNER JOIN StatusMaster SMS WITH(NOLOCK) 
					ON SMS.StatusID = RST.StatusID 
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) 
					ON JTM.JobTitleID= SimRM.JobTitleID 
						AND SimRM.JobTitleID = RM.JobTitleID 
				WHERE SimRM.RequirementID = @RequirementID
					AND RM.RequirementID <> @RequirementID

				DROP TABLE #tbl_keyword
			END
		
		; WITH CTEForDuplicateDel
			AS(
				SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY ID) RN, ID 
				FROM  #tbl
			)
			DELETE FROM #tbl WHERE ID IN (SELECT id FROM CTEForDuplicateDel  WHERE RN > 1)
		 
		
	
		 
		Select tt.RequirementID
			,tt.RequirementCode
			,tt.StatusName
			,tt.JobTitleText
						
			,(SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
					INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE SS.ActionID = 1
					AND S.RequirementID = tt.RequirementID					
					AND NOT EXISTS(SELECT 1 FROM Selection WHERE RequirementID=@RequirementID and CandidateID=S.CandidateID)
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList WHERE CandidateID=S.CandidateID )
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_FlagCandidateList WHERE CandidateID=S.CandidateID )
				) AS Screening
			
			,(SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE S.RequirementID = tt.RequirementID
					AND SS.ActionID > 1
					AND SS.ActionID NOT IN (9,10)
					AND NOT EXISTS(SELECT 1 FROM Selection WHERE RequirementID=@RequirementID and CandidateID=S.CandidateID)
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList WHERE CandidateID=S.CandidateID )				
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_FlagCandidateList WHERE CandidateID=S.CandidateID )
				) AS AfterScreening
			
			,(SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
					INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE S.RequirementID = tt.RequirementID
					AND NOT EXISTS(SELECT 1 FROM Selection WHERE RequirementID=@RequirementID and CandidateID=S.CandidateID)
					AND SS.ActionID IN (9)	
				) AS Rejected			
			,COUNT(1) OVER () TotalCount
		FROM #tbl tt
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

