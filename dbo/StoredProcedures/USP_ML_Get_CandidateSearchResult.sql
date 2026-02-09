

CREATE PROCEDURE [USP_ML_Get_CandidateSearchResult] 

/*
Author		 : Mehul
Updated On	 : 30/08/2019
Description	 : Fecth records for Candidate 
Parameters	 : exec [USP_ML_Get_CandidateSearchResult]   

DECLARE 
*/
@Text1 varchar(2000) = '"Risk Analyst"'
,@Text2 varchar(2000) = '"senior","consultant","analyst","assistant","intern"' 
,@Text3 varchar(2000) = '"Control","Rollout"," Cyber Security","Legal"," Methods"," Security Awareness"' 
,@Text4 varchar(2000) = '"control","rationality","targeting","legal","illegal","understanding","methods"' 
,@Zipcode NVARCHAR(20) = '11201'
,@Miles INT  = 10
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @Time DATETIME= getdate();

		    IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL
				BEGIN
					DROP TABLE #tmpZip
				END
			 
		    IF OBJECT_ID('tempdb..#TestRecords') IS NOT NULL
				BEGIN
					DROP TABLE #TestRecords
				END  

		    IF OBJECT_ID('tempdb..#CandidateRecords') IS NOT NULL
				BEGIN
					DROP TABLE #CandidateRecords
				END  
						 
			CREATE TABLE #CandidateRecords(CandidateID INT, SearchString1 Varchar(50), SearchString2 Varchar(50), SearchString3 Varchar(50), SearchString4 Varchar(50))
			CREATE TABLE #tmpZip (ZIPCode VARCHAR(50),Latitude DECIMAL,Longitude	DECIMAL,Miles DECIMAL)
			--===========Find miles/distance from req to candidate. @zipcode lat long
			DECLARE @StartLatitude FLOAT, @StartLongitude FLOAT--, @ZipCode NVARCHAR(20) = ''	;
			--===========================================
 
			DECLARE @GEO1 GEOGRAPHY
			--==================================================
			IF @ZipCode <> '0' and EXISTS (SELECT 1 FROM Zipcodemaster WITH (NOLOCK) WHERE ZipCode = @ZipCode)
				BEGIN						
						
				Select @StartLatitude = AD.Latitude, @StartLongitude = AD.Longitude  FROM 
				[dbo].Beta_vw_AddressDetail AD WITH(NOLOCK) 
				WHERE AD.ZIPCode = @Zipcode
								
					SET @geo1= GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326)
					
					INSERT INTO #tmpZip(ZIPCode ,Latitude ,Longitude	,Miles)
					SELECT ZIPCode
					    ,Latitude
					    ,Longitude
					    ,ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) AS Miles  
					FROM ZIPCodeMaster  WITH(NOLOCK) 
						WHERE  ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= @Miles
				END
				 
			 
			 Select *, ROW_NUMBER() Over(Order by Data) SSNo INTO #TestRecords FROM (
				Select 1 as [TxtNo], * from DBO.Split(@Text1,',')
				UNION ALL
				Select 2 as [TxtNo], * from DBO.Split(@Text2,',')
				UNION ALL
				Select 3 as [TxtNo], * from DBO.Split(@Text3,',')
				UNION ALL
				Select 4 as [TxtNo], * from DBO.Split(@Text4,',')
				)X

			 DECLARE @min INT = 1 
			 WHILE @Min <= (Select Count(1) from #TestRecords )
				BEGIN 
				DECLARE @SearchString VARCHAR(50) = '""', @Tx int = 0 
				Select @SearchString = DATA, @Tx = [TxtNo] from #TestRecords where SSNo = @min
					
				INSERT INTO  #CandidateRecords
					   (
							 CandidateID, 
							 SearchString1, 
							 SearchString2, 
							 SearchString3, 
							 SearchString4 
					   )
				SELECT  CM.CandidateID, 
					   CASE 
						  WHEN @Tx = 1
							 THEN @SearchString
					   ELSE 
						  NULL
					   END,
					   CASE 
						  WHEN @Tx = 2
							 THEN @SearchString
					   ELSE 
						  NULL
						  END,
					   CASE 
						  WHEN @Tx = 3
							 THEN @SearchString
					   ELSE 
						  NULL
					   END,
					   CASE 
						  WHEN @Tx = 4
							 THEN @SearchString
					   ELSE 
						  NULL
					   END   						   
					   FROM CandidateResume CR WITH (NOLOCK)  
					   INNER JOIN [dbo].[Beta_vw_Candidate_All_Detail] CM WITH(NOLOCK) ON CR.CandidateID = CM.CandidateID
								WHERE CONTAINS(CR.ResumeContent, @SearchString)
								AND ((@ZipCode <> '0' AND 
								EXISTS(SELECT 1 FROM #tmpZip T WITH(NOLOCK) WHERE T.ZIPCode = CM.ZIPCode))
								    OR 
								    (@ZipCode = '0' and 1 = 1))


				SET @Min = @min +1
				END
				


				SELECT REPLACE(TCM.SearchString1,'"','') SearchString1,
					   REPLACE(TCM.SearchString2,'"','') SearchString2,
					   REPLACE(TCM.SearchString3,'"','') SearchString3,
					   REPLACE(TCM.SearchString4,'"','') SearchString4, 
					   CM.CandidateID
					   --Cm.CandidateName,
					   --CM.CityName,
					   --CM.StateShortName,
					   --CM.ZIPCode,
					   --Cnt.[CountryShortName], 
					  --(Select top 1 ResumeID from CandidateResume CR WITH(NOLOCK) Where TCM.CandidateID = CR.CandidateID ORDER BY ResumeID DESC) ResumeID
					from [dbo].[Beta_vw_Candidate_All_Detail] CM WITH(NOLOCK) 
					INNER JOIN #CandidateRecords TCM WITH(NOLOCK) ON TCM.CandidateID = CM.CandidateID
					LEFT JOIN [dbo].[Beta_vw_ZipcodeDetail] Cnt WITH(NOLOCK) ON Cnt.[ZIPCode] = CM.[ZIPCode]
					Where EXISTS(SELECT 1 FROM #tmpZip T WITH(NOLOCK) WHERE T.ZIPCode = CM.ZIPCode)
				
				--Select SearchString1,
				--	  SearchString2,
				--	  SearchString3,
				--	  SearchString4, 
				--	  CandidateID FROM  #CCAnd

				--SELECT DISTINCT CM.CandidateID,
				--	  (Select top 1 cr.ResumeContent from CandidateResume CR WITH(NOLOCK) Where TCM.CandidateID = CR.CandidateID ORDER BY ResumeID DESC) ResumeID
				--	from [dbo].[Beta_vw_Candidate_All_Detail] CM WITH(NOLOCK) 
				--	INNER JOIN #CandidateRecords TCM WITH(NOLOCK) ON TCM.CandidateID = CM.CandidateID
				--	LEFT JOIN [dbo].[Beta_vw_ZipcodeDetail] Cnt WITH(NOLOCK) ON Cnt.[ZIPCode] = CM.[ZIPCode]
				--	Where EXISTS(SELECT 1 FROM #tmpZip T WITH(NOLOCK) WHERE T.ZIPCode = CM.ZIPCode)
				--	--and EXISTS(Select 1 from #CCAnd where CM.CandidateID = #CCAnd.CandidateID)


			 
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

