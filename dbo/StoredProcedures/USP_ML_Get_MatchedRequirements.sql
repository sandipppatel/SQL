CREATE PROCEDURE [USP_ML_Get_MatchedRequirements] 

/* 
Author		 : Sandip Patel
Updated On	 : 14/11/2019
Description	 : Fecth records for Requirement
Parameters	 : EXEC [USP_ML_Get_MatchedRequirements]  1646159 


SELECT * FROM RequirementMaster where RequirementID = 62529
SELECT * FROM RequirementSearchString where RequirementID = 62529
SELECT * FROM RequirementLocation where RequirementID = 211
DECLARE 
*/
@CandidateID INT  = 0
AS
     BEGIN
         BEGIN TRY
            SET NOCOUNT ON;
		  DECLARE @ResumeMatchDate Datetime  = null, @Min numeric(9,2) = 0.00 , @Max numeric(9,2) = 0.00 ;

		  IF Exists(Select 1 from ResumeMatch WITH(NOLOCK) Where Source = 'C' and CandidateID = @CandidateID )
		  BEGIN
			SET @ResumeMatchDate = (SELECT TOP 1 CreatedDate from ResumeMatch WITH(NOLOCK) Where Source = 'C' and CandidateID = @CandidateID Order by CreatedDate DESC)
		  END

             DECLARE @Time DATETIME= getdate(), @Zipcode varchar(10) = '';

		   Select @Zipcode = zipcode from vw_CandidateBasicDetail WItH(NOLOCK) WHERE CandidateID = @CandidateID

		   Select --@Min = (PayRate * 0.90), @Max = (PayRate * 1.50) 
				@Min = (PayRate - 5) , @Max = (PayRate + 20)
			 FROM Selection S WITH(NOLOCK)
						 INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
						 INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
						 INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
						 INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
					 WHERE S.CandidateID = @CandidateID
		    
		   IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL
				BEGIN
					DROP TABLE #tmpZip
				END
		   IF OBJECT_ID('tempdb..#ReqList') IS NOT NULL
				BEGIN
					DROP TABLE #ReqList
				END

			CREATE TABLE #tmpZip (ZIPCode VARCHAR(50),Latitude DECIMAL,Longitude	DECIMAL,Miles DECIMAL)
			--===========Find miles/distance from req to candidate. @zipcode lat long
			DECLARE @StartLatitude FLOAT, @StartLongitude FLOAT;
			--===========================================
 
			Select @StartLatitude = AD.Latitude, @StartLongitude = AD.Longitude  FROM [dbo].Beta_vw_AddressDetail AD WITH(NOLOCK) 
				WHERE AD.ZIPCode = @Zipcode
 

			--=========================================
 
			DECLARE @GEO1 GEOGRAPHY
			--==================================================
			IF EXISTS (SELECT 1 FROM Zipcodemaster WITH (NOLOCK) WHERE ZipCode = @ZipCode)
			 and @StartLatitude IS NOT NULL AND  @StartLongitude IS NOT NULL
				BEGIN						
				      									
					SET @geo1= GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326)
					
					INSERT INTO #tmpZip(ZIPCode ,Latitude ,Longitude	,Miles)
					SELECT ZIPCode
					    ,Latitude
					    ,Longitude
					    ,ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) AS Miles  
					FROM ZIPCodeMaster  WITH(NOLOCK) 
						WHERE  ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= 30
				 
				END
				ELSE 
				BEGIN
				    Select '' AS RequirementId, '' AS JobTitleText, '' AS RequirementJobDescription, @Zipcode AS ZIPCode
				    RETURN;
				END
			 



			 Select * INTO #ReqList from (
			 SELECT RM.RequirementId, 
						jm.JobTitleText, 
						--Replace(dbo.usp_ClearHTMLTags(RM.RequirementJobDescription),'&nbsp;','') 
						RM.RequirementJobDescription AS RequirementJobDescription,
						AD.ZIPCode
					from RequirementMaster RM WITH(NOLOCK) 
					inner join RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID = RM.RequirementID
					inner join [dbo].[Beta_vw_AddressDetail] AD WITH(NOLOCK) ON AD.AddressID = RL.AddressID
					inner join JobTitleMaster JM with(NOLOCk) on jm.JobTitleID = Rm.JobTitleID 
					inner join RequirementStatusTxn RST with(NOLOCk) on RST.RequirementID = Rm.RequirementID
					WHERE EXISTS(SELECT 1 FROM #tmpZip T WITH(NOLOCK) WHERE T.ZIPCode = AD.ZIPCode)
						  AND RST.StatusID IN (1,2,10,11)
						  AND ((@ResumeMatchDate is null and 1=1) OR (@ResumeMatchDate is not null and 
							 RM.CreatedDate > @ResumeMatchDate))
						  AND (RM.RequirementJobDescription is not null and RequirementJobDescription <> '')
						  AND ((@Min > 0.00 and  
						  Exists ( Select 1 from RequirementRate RR WITH(NOLOCK) where ( PayRateToCandidate between @min and @max ) and RR.RequirementID = RM.RequirementID ))
							 OR (@Min = 0.00 and 1 = 1 ))
				
				UNION ALL
				SELECT  RM.RequirementId, 
						jm.JobTitleText, 
						--Replace(dbo.usp_ClearHTMLTags(RM.RequirementJobDescription),'&nbsp;','') 
						RM.RequirementJobDescription AS RequirementJobDescription,
						isnull(AD.ZIPCode, '00000') AS ZIPCode
					from RequirementMaster RM WITH(NOLOCK) 
					LEFT join RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID = RM.RequirementID
					Left join [dbo].[Beta_vw_AddressDetail] AD WITH(NOLOCK) ON AD.AddressID = RL.AddressID
					inner join JobTitleMaster JM with(NOLOCk) on jm.JobTitleID = Rm.JobTitleID 
					inner join RequirementStatusTxn RST with(NOLOCk) on RST.RequirementID = Rm.RequirementID
					WHERE RM.IsRemoteLocation = 1
						  AND RST.StatusID IN (1,2,10,11)
						  AND ((@ResumeMatchDate is null and 1=1) OR (@ResumeMatchDate is not null and 
							 RM.CreatedDate > @ResumeMatchDate))
						  AND (RM.RequirementJobDescription is not null and RequirementJobDescription <> '')
						  AND ((@Min > 0.00 and  
						  Exists ( Select 1 from RequirementRate RR WITH(NOLOCK) where ( PayRateToCandidate between @min and @max ) and RR.RequirementID = RM.RequirementID ))
							 OR (@Min = 0.00 and 1 = 1 ))
			 )x

				
			IF Exists(SELECT  1 from #ReqList RM WITH(NOLOCK) )
				BEGIN
				    Select * from #ReqList			 
				END
				ELSE
				BEGIN
				SELECT null RequirementId, 
						null JobTitleText, 
						null RequirementJobDescription,
						null ZIPCode
				END  
				     
				 
					    
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

