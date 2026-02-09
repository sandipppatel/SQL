
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_CandidatesByCompanyId]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 29-May-2023
-- Description	: Get all Candidate details by Requirement ID

-- Update History :
 --Updated resume ID and removed duplicates on 08-Aug-2023 by Aravindhan
 --Updates script to fix disconnect and Assigned Member count Issue on 10-Oct-2023
-- =============================================
/*

		--Exec Usp_SC_SupportProvider_GetAll_CandidatesByCompanyId  
		@CompanyID = 32,@PageSize=100,@Skills= 'analysts'

		Exec Usp_SC_SupportProvider_GetAll_CandidatesByCompanyId  
		@CompanyID = 4476,@PageSize=100,@AssignedCandidates = 'Y' , @userid = 12245

		,@ZipcodeNames = '60516'
		,@CityIDs='2974' 
*/
--==============================================
/*Change History
	Sr,No         Name               Date              CAB ID/Reason                       Changes 
	1			Aravindhan			06-Sep+2023			Bug Fix							Included Desired JobTitle
	2			Aravindhan			30-Oct-2023			Bug Fix							Changes for filter count and display candidates accordingly
-- =============================================
*/


@PageNo AS INT = 1,
@PageSize AS INT = 10,  
@OrderBy AS VARCHAR(250) = 'Date',
@SortBy AS VARCHAR(10) = 'DESC',
@CompanyID AS INT = 0,
@CityIDs AS VARCHAR(2000) = NULL,
@Skills AS VARCHAR(2000) = NULL,
@Experience AS INT = 0,
@Miles AS INT = 0,
@ZipCode AS VARCHAR(10) = NULL,
@FreeTextSearch AS VARCHAR(200) =NULL
,@UserID INT=0
,@StateNames AS VARCHAR(2000) = NULL
,@ZipcodeNames AS VARCHAR(2000) = NULL
,@CountryID AS INT = 0
,@RestrictedToClients  AS VARCHAR(250) = NULL
,@AssignedCandidates AS VARCHAR(10) = NULL
,@DisconnectedCandidates  AS VARCHAR(10) = NULL
AS
BEGIN
	BEGIN TRY
	  SET NOCOUNT ON;

		DECLARE @HighLatitude FLOAT;
		DECLARE @LowLatitude FLOAT;
		DECLARE @HighLongitude FLOAT;
		DECLARE @LowLongitude FLOAT;
		DECLARE @StartLatitude FLOAT;
		DECLARE @StartLongitude FLOAT;
		DECLARE @LatitudeRange FLOAT;
		DECLARE @LongitudeRange FLOAT;

		CREATE TABLE #CandidateSearch(CandidateID INT); 
		CREATE TABLE #FinalCandidateSearch(CandidateID INT,RowNum INT); 
		
		DECLARE @Cnt int=1					
			IF @CompanyID>0
			BEGIN
				
				
										
				IF @DisconnectedCandidates IS NOT NULL AND @DisconnectedCandidates  <> '' AND @DisconnectedCandidates = 'Y' AND @AssignedCandidates IS NULL
				
				INSERT INTO #CandidateSearch
								SELECT
									CandidateID								
									FROM  CandidateCompanyMaster Cand  WITH (NOLOCK)
									WHERE Cand.CompanyID = @CompanyID  AND StatusID = 5
										AND Cand.IsActive = 0
				
				ELSE IF @DisconnectedCandidates = 'Y' AND @AssignedCandidates = 'Y'

					
				INSERT INTO #CandidateSearch
								SELECT
									CandidateID								
									FROM  CandidateCompanyMaster Cand  WITH (NOLOCK)
									WHERE Cand.CompanyID = @CompanyID  AND StatusID = 5
										AND Cand.IsActive = 0
					UNION
								
							SELECT DISTINCT 
								CCM.CandidateID 
							--FROM #CandidateSearch cand
						  
							FROM CandidateCompanyMaster CCM WITH (NOLOCK) 
								--ON CCM.CandidateID = 	cand.CandidateID
							INNER JOIN CandidateAssignTxn CATxn WITH (NOLOCK) 
								ON CCM.CandidateID = CATxn.CandidateID 
								
							
							WHERE 
							 CCM.CompanyID = @CompanyID  AND (StatusID in (2,5))
										AND CCM.IsActive = 1 AND CATxn.UserID = @UserID
				ELSE
				
				INSERT INTO #CandidateSearch
								SELECT
									CandidateID								
									FROM  CandidateCompanyMaster Cand  WITH (NOLOCK)
									WHERE Cand.CompanyID = @CompanyID  AND (StatusID in (2,5))
													
				IF @CityIDs IS NOT NULL AND @CityIDs IS NOT NULL
					BEGIN
						SET @Cnt=@Cnt+1
						INSERT INTO #CandidateSearch
							SELECT DISTINCT 
								Cand.CandidateID 
							FROM #CandidateSearch Cand WITH (NOLOCK)
								INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)
									ON CCT.CandidateID = cand.CandidateID
								INNER JOIN AddressMASter AM WITH (NOLOCK)
									ON AM.AddressID = CCT.AddressID
								INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)
									ON AM.ZIPCodeID = ZCM.ZIPCodeID
								INNER JOIN CityMaster CM WITH (NOLOCK)
									ON CM.CityID = ZCM.CityID 							
								WHERE  
								(ZCM.CityID IN (SELECT data FROM dbo.Udf_SC_Split(@CityIDs,',')))	 
								--(CM.CityName IN (SELECT data FROM dbo.Udf_SC_Split(@CityIDs,',')))				   
					END		
					
				
				IF @Skills IS NOT NULL AND @Skills <> ''
					BEGIN
						SET @Cnt=@Cnt+1
						INSERT INTO #CandidateSearch
							SELECT DISTINCT 
								Cand.CandidateID 
							FROM #CandidateSearch cand
								INNER JOIN CandidateResume CR WITH (NOLOCK) 
								ON Cand.CandidateID = CR.CandidateID
							INNER JOIN ResumeSkills RS WITH (NOLOCK) 
								ON CR.ResumeID = RS.ResumeID
							LEFT join SkillDetail SD WITH (NOLOCK) 
								ON RS.SkillsID = SD.SkillsID
							LEFT join SkillMaster SM WITH (NOLOCK) 
								ON SD.SkillID = SM.SkillID
							WHERE SM.SkillName IN (SELECT data FROM dbo.Udf_SC_Split(@Skills,','))						         
					END
						
						IF @RestrictedToClients IS NOT NULL AND @RestrictedToClients  <> ''
					BEGIN
						SET @Cnt=@Cnt+1
						INSERT INTO #CandidateSearch
							SELECT DISTINCT 
								Cand.CandidateID 
							FROM #CandidateSearch cand
							INNER JOIN CandidateMaster CAN WITH (NOLOCK) 
								ON Cand.CandidateID = CAN.CandidateID
							
							WHERE CAN.ClientID IN (SELECT data FROM dbo.Udf_SC_Split(@RestrictedToClients,',')) 					         
					END
					
					IF @AssignedCandidates IS NOT NULL AND @AssignedCandidates  <> '' AND @DisconnectedCandidates IS NULL
					BEGIN
						SET @Cnt=@Cnt+1
						INSERT INTO #CandidateSearch
							SELECT DISTINCT 
								Cand.CandidateID 
							FROM #CandidateSearch cand
							INNER JOIN CandidateAssignTxn CATxn WITH (NOLOCK) 
								ON Cand.CandidateID = CATxn.CandidateID   
							INNER JOIN CandidateCompanyMaster CCM WITH (NOLOCK) 
								ON CCM.CandidateID = 	cand.CandidateID
								
							
							WHERE @AssignedCandidates = 'Y' AND
							 CCM.CompanyID = @CompanyID  AND (StatusID in (2,5))
										AND CCM.IsActive = 1
										 AND CATxn.UserID = @UserID
							
							 					         
					END
		
		--IF @DisconnectedCandidates IS NOT NULL AND @DisconnectedCandidates  <> '' AND @DisconnectedCandidates = 'Y'
		--			BEGIN
		--				SET @Cnt=@Cnt+1
		--				INSERT INTO #CandidateSearch
		--					SELECT DISTINCT 
		--						Cand.CandidateID 
		--					FROM #CandidateSearch cand
		--					INNER JOIN CandidateCompanyMaster CCM WITH (NOLOCK) 
		--						ON Cand.CandidateID = CCM.CandidateID						
							
		--					WHERE   CCM.IsActive = 0  AND StatusID = 5			         
		--			END

				IF @FreeTextSearch != '""' 
					BEGIN	
						SET @Cnt=@Cnt+1		
						INSERT INTO #CandidateSearch		
						SELECT DISTINCT 
								CBD.CandidateID 
						FROM #CandidateSearch cand
						INNER JOIN vw_SC_CandidateBasicDetail CBD WITH(NOLOCK)
							ON CBD.CandidateID = Cand.CandidateID
							AND EXISTS 
						(SELECT value FROM STRING_SPLIT(@FreeTextSearch, ',') 											
						WHERE dbo.UDF_SC_TrimX(value)<>'' AND (cbd.candidatename like '%'+ value+'%')  )	
						
					END
		
				IF @StateNames IS NOT NULL AND @StateNames IS NOT NULL
					BEGIN
						SET @Cnt=@Cnt+1
						INSERT INTO #CandidateSearch
							SELECT DISTINCT 
								Cand.CandidateID 
							FROM #CandidateSearch Cand WITH (NOLOCK)
								INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)
									ON CCT.CandidateID = cand.CandidateID
								INNER JOIN AddressMASter AM WITH (NOLOCK)
									ON AM.AddressID = CCT.AddressID
								INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)
									ON AM.ZIPCodeID = ZCM.ZIPCodeID
								INNER JOIN CityMaster CM WITH (NOLOCK)
									ON CM.CityID = ZCM.CityID 	
								LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)
									ON SM.StateID = CM.StateID
								WHERE SM.StateID IN (SELECT Data FROM dbo.Udf_SC_Split(@StateNames,','))						
														   
					END

				IF @ZipcodeNames IS NOT NULL AND @ZipcodeNames IS NOT NULL
					BEGIN
						SET @Cnt=@Cnt+1
						INSERT INTO #CandidateSearch
							SELECT DISTINCT 
								Cand.CandidateID 
							FROM #CandidateSearch Cand WITH (NOLOCK)
								INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)
									ON CCT.CandidateID = cand.CandidateID
								INNER JOIN AddressMASter AM WITH (NOLOCK)
									ON AM.AddressID = CCT.AddressID
								INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)
									ON AM.ZIPCodeID = ZCM.ZIPCodeID
								INNER JOIN CityMaster CM WITH (NOLOCK)
									ON CM.CityID = ZCM.CityID 	
								LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)
									ON SM.StateID = CM.StateID
							WHERE ZCM.ZIPCodeID IN (SELECT Data FROM dbo.Udf_SC_Split(@ZipcodeNames,','))							   
					END

						IF @CountryID IS NOT NULL AND @CountryID > 0
						
					BEGIN	
					SET @Cnt=@Cnt+1					
						INSERT INTO #CandidateSearch
							SELECT DISTINCT 
								Cand.CandidateID 
							FROM #CandidateSearch Cand WITH (NOLOCK)
								LEFT JOIN CandidateMaster CM WITH (NOLOCK)
									ON CM.CandidateID = cand.CandidateID
								
							WHERE CM.CountryID =  @CountryID							   
					END
					
				IF @Miles IS NOT NULL AND @Miles <> 0 AND @ZipCode IS NOT NULL AND @ZipCode <> '' 
					BEGIN
						SET @Cnt=@Cnt+1
						SELECT @StartLatitude = Latitude, @StartLongitude = Longitude FROM Zipcodemaster WITH (NOLOCK)
						WHERE ZipCode = @ZipCode;
				
						SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);
						SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;
						SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);
						SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;
						SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));
						SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;
		
						INSERT INTO #CandidateSearch
						SELECT DISTINCT 
							Cand.CandidateID 
							FROM #CandidateSearch Cand WITH (NOLOCK)
							INNER JOIN	vw_SC_CandidateBasicDetail VCD WITH(NOLOCK)
								ON VCD.CandidateID = Cand.CandidateID
							WHERE (VCD.Longitude BETWEEN @LowLongitude AND @HighLongitude
							AND VCD.Latitude BETWEEN @LowLatitude AND @HighLatitude)					
					END
						
				INSERT INTO #FinalCandidateSearch(CandidateID,RowNum)		
				SELECT  CandidateID,Row_Number() Over(partition by candidateID Order by CandidateID DESC) RowNum 
				FROM #CandidateSearch;						
				
				DELETE FROM #FinalCandidateSearch WHERE rownum<>@cnt
			
				IF @PageSize = 0 
					BEGIN
					Select @PageSize = Count(0) from #FinalCandidateSearch
				    END
				 DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;

				 DECLARE @TotCount INT = 0;
				 Select @TotCount = Count(0) from #FinalCandidateSearch


				SELECT 		
					CBD.CandidateID,	
					CBD.FirstName,
					CBD.LastName,			
					ISNULL(CBD.FirstName, '')+' '+ISNULL(CBD.LastName, '') AS CandidateName	,						
					CBD.Email AS Email,
					CBD.Mobile AS PhoneNumber,
					CBD.City,
					CBD.State,
					CBD.ZipCode,
					CM.ClientID,
					CMA.ClientName,
					CM.OtherClientJobRestrictTime,	
					CM.CountryID,													
					JobTitleText = ( SELECT STUFF((SELECT ','+ LTRIM(RTRIM(JM.JobTitleText))
					FROM CandidateDesiredJobTitleTxn CDJT WITH(NOLOCK)
						LEFT JOIN JobTitleMaster JM WITH(NOLOCK)
							ON JM.JobTitleID = CDJT.JobTitleID
						WHERE  --JM.CompanyID = @CompanyID
						  CDJT.CandidateID =  FS.CandidateID	
						FOR XML PATH('')), 1, 1, '')),						
					CBD.CreatedDate,
					resumes.ResumeID  AS ResumeId,										
					@TotCount AS TotalCount							
					,AssignedMembers=( SELECT STUFF((SELECT ','+ LTRIM(RTRIM(UM.DisplayUserName))
					FROM CandidateAssignTxn CAT WITH(NOLOCK)
						LEFT JOIN UserMaster UM WITH(NOLOCK)
							ON UM.UserID = CAT.UserID
						WHERE CAT.CompanyID = @CompanyID AND UM.CompanyID = @CompanyID
						 AND CAT.CandidateID =  FS.CandidateID	
						FOR XML PATH('')), 1, 1, ''))								
				FROM #FinalCandidateSearch FS 

				LEFT JOIN vw_SC_CandidateBasicDetail CBD WITH (NOLOCK) ON CBD.CandidateID = FS.CandidateID	
				LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CBD.CandidateID = CM.CandidateID						
				LEFT JOIN CandidateResume CR  WITH (NOLOCK) ON CR.CandidateID = FS.CandidateID
				LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
				LEFT OUTER JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
				LEFT OUTER JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID
				LEFT OUTER JOIN JobTitleMaster JM  WITH (NOLOCK) ON JM.JobTitleID = EJT.JobTitleID
				--LEFT JOIN SubmissionResume SR  WITH (NOLOCK) ON SR.CandidateID = FS.CandidateID	
				LEFT JOIN (select ResumeID,CandidateID,ROW_NUMBER() Over(partition by CandidateID Order by ResumeID DESC) RowNum
				 FROM SubmissionResume SR  WITH (NOLOCK) 
				 )resumes on resumes.CandidateID=FS.CandidateID and resumes.RowNum=1
				LEFT OUTER JOIN ClientMaster CMA  WITH (NOLOCK) ON CMA.ClientID = CM.ClientID
													
				ORDER BY /*Category, MinJAI, MinLAI, Skill*/
					CASE
		                WHEN @OrderBy = 'Date'
		                     AND (@SortBy = 'DESC')
		                THEN CBD.CreatedDate
		            END DESC,
					CASE
		                WHEN @OrderBy = 'Date'
		                     AND (@SortBy = 'ASC')
		                THEN CBD.CreatedDate
		           END ASC														
				OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY
		        OPTION(RECOMPILE);
		
			END



		DROP TABLE #CandidateSearch;
		DROP TABLE #FinalCandidateSearch;
	  SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
    END CATCH;
END

GO

