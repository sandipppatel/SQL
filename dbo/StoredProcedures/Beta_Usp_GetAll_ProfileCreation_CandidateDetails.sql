--/****** Object:  StoredProcedure [dbo].[Beta_Usp_GetAll_ProfileCreation_CandidateDetails]    Script Date: 04-05-2023 13:44:06 ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO

CREATE PROCEDURE [Beta_Usp_GetAll_ProfileCreation_CandidateDetails]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 04-02-2021
	-- Description	: Get All Record of Candidate fro ProfileCreation
	--Parameters	: Exec [Beta_Usp_GetAll_ProfileCreation_CandidateDetails] 1,50,1
	--page size=40

	--CandidateProcessed=40
	--CandidateProcessed=40+40=80
	--CandidateProcessed=40+40=200

	--CandidateProcessed=40+40=240> Limit=200
	/* Changed History
	Srno		Updated on		Updated By				Desc
	1			31-Oct-2023		Sandip Patel			Troubleshoot the SP Perfomance due to getting time out issue
	*/
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 50
	,@CompanyID INT = 1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		
			--test for more pages candidate not parse

			--SELECT  CM.CandidateID As CandidateID,
			--			CR.ResumeContent AS ResumeContent,
			--			CR.ResumeID as CandidateResumeID,
			--			0 as SubmissionResumeID
			--		FROM  CandidateMaster CM 
			--		LEFT JOIN RchilliDetailsMaster RDM WITH(NOLOCK) ON CM.CandidateID=RDM.CandidateID
			--		LEFT JOIN CandidateResume CR WITH(NOLOCK) ON CM.CandidateID=CR.CandidateID					
			--		WHERE RDM.RchilliDetailsMasterID IS NULL
			--		AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)
			--		 AND NOT EXISTS(SELECT 1 FROM Beta_vw_FlagCandidateList CF WITH(NOLOCK) WHERE CF.candidateID=CM.CandidateID)	
			--		 AND CM.CompanyID=1					 
			--		 AND CM.CandidateID=1941058 
					 --added for check and test



			DECLARE @CandidateParsed INT=0 , @CandidateToProcess INT=0 , @CandidateParseLimit INT =0,@CandiateParseDate DATE='';	
			
			SELECT TOP 1 @PageSize=CAST(KeyValue AS INT) FROM AppConfig WITH(NOLOCK) 
				WHERE KeyText='RchilliParse.PastCandiates.CandidateToProcess' AND CAST(CompanyID AS INT) = CAST(@CompanyID as INT)
			
			SELECT TOP 1 @CandidateParsed=CAST(KeyValue AS INT) FROM AppConfig WITH(NOLOCK) 
				WHERE KeyText='RchilliParse.PastCandiates.CandidateProcessed' AND CAST(CompanyID AS INT) = CAST(@CompanyID as INT)
			
			--SET @CandidateParsed = 100

			SELECT TOP 1 @CandidateParseLimit=CAST(KeyValue AS INT) FROM AppConfig WITH(NOLOCK) 
				WHERE KeyText='RchilliParse.PastCandiates.Limit' AND CAST(CompanyID AS INT) = CAST(@CompanyID as INT)
			
			SELECT TOP 1 @CandiateParseDate=CAST(KeyValue AS DATE) FROM AppConfig WITH(NOLOCK) 
				WHERE KeyText='RchilliParse.PastCandiates.ParseDate' AND CAST(CompanyID AS INT) = CAST(@CompanyID as INT)

			IF(@CandiateParseDate<>CAST(GETDATE() as DATE)) -- Update the count of parsed candidates to 0 everyday (1st time execution in a day)
				BEGIN 
					UPDATE AppConfig SET KeyValue=0 WHERE KeyText='RchilliParse.PastCandiates.CandidateProcessed' AND CAST(CompanyID AS INT) = CAST(@CompanyID as INT)
					UPDATE AppConfig SET KeyValue=CAST(GETDATE() as DATE) WHERE KeyText='RchilliParse.PastCandiates.ParseDate'AND CAST(CompanyID AS INT) = CAST(@CompanyID as INT)
				END

			--SELECT @CandidateParsed ,  @CandidateParseLimit

			IF (@CandidateParsed<@CandidateParseLimit)
				BEGIN
				--Select 'adsasdsadasdasdasd'

				IF ObjecT_ID('tempdb..#CandResume') IS NOT NULL
				BEGIN
					DROP TABLE #CandResume
				END;

				SELECT cm.CandidateID  INTO #CandResume 
				 FROM DisplayCandidateResume Cm WITH(NOLOCK)
				WHERE CM.CompanyID=1 
				AND LEN(Cm.HTMLResumeContent) < 50000
				AND not Contains( Cm.HTMLResumeContent, '"<!DOCTYPE html>
													<html> 
													<head>
													</head>
													<body>

													</body>
													</html>"')
				ORDER BY CM.CandidateID DESC  OFFSET 1  ROWS
				FETCH NEXT 2000 ROWS ONLY OPTION (RECOMPILE);

				;WITH Cands as (
				Select Cm.CandidateID from #CandResume cm
				WHERE NOT EXISTS( SELECT 1 FROM RchilliProfileCreationNotParsedTxn notparse  WITH(NOLOCK) Where notparse.CandidateID = Cm.CandidateID)
				AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)
				AND NOT EXISTS(SELECT 1 FROM Beta_vw_FlagCandidateList CF WITH(NOLOCK) WHERE CF.candidateID=CM.CandidateID)	
				AND not EXISTS( SELECT 1 FROM RchilliDetailsMaster RDM  WITH(NOLOCK) Where RDM.CandidateID = Cm.CandidateID)
				)
					SELECT  CM.CandidateID As CandidateID,
						CR.HTMLResumeContent AS ResumeContent,
						CR.DisplayCandidateResumeID as CandidateResumeID,
						--SubmissionResumeID.ResumeID as SubmissionResumeID
						0 as SubmissionResumeID
					FROM  CandidateMaster CM WITH(NOLOCK)
					INNER JOIN Cands  WITH(NOLOCK) ON CM.CandidateID = Cands.CandidateID		
					--LEFT JOIN RchilliDetailsMaster RDM WITH(NOLOCK) ON CM.CandidateID=RDM.CandidateID
					LEFT JOIN DisplayCandidateResume CR WITH(NOLOCK) ON CM.CandidateID=CR.CandidateID					
					--LEFT OUTER JOIN (
					--	SELECT ResumeID,ED.CandidateID
					--	FROM SubmissionResume ED WITH(NOLOCK) 
					--	WHERE ResumeID = (SELECT Max(ED1.ResumeID) FROM SubmissionResume ED1 WITH(NOLOCK)
					--			WHERE ED.CandidateID = ED1.CandidateID 
					--			AND ED1.CompanyID=@CompanyID
					--			GROUP BY ED1.CandidateID)
					--	) SubmissionResumeID ON SubmissionResumeID.CandidateID = CM.CandidateID
					--WHERE --RDM.RchilliDetailsMasterID IS NULL
					--   NOT EXISTS( SELECT 1 FROM RchilliProfileCreationNotParsedTxn notparse  WITH(NOLOCK) Where notparse.CandidateID = CM.CandidateID)
					-- AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)
					-- AND NOT EXISTS(SELECT 1 FROM Beta_vw_FlagCandidateList CF WITH(NOLOCK) WHERE CF.candidateID=CM.CandidateID)	
					 
					 --AND CAST(CM.CompanyID AS INT) = CAST(@CompanyID as INT)
					 --AND LEN(CR.HTMLResumeContent)<50000
					 --AND LEN(CR.HTMLResumeContent)<1000
					ORDER BY CM.CandidateID DESC  OFFSET @pageNo  ROWS
						FETCH NEXT @pageSize ROWS ONLY OPTION (RECOMPILE);	
					
					SET @CandidateParsed=@CandidateParsed + @pageSize

					UPDATE AppConfig SET Keyvalue=@CandidateParsed 
					WHERE KeyText='RchilliParse.PastCandiates.CandidateProcessed' 
					AND CAST(CompanyID AS INT) = CAST(@CompanyID as INT)

					--select 12112 as id
				END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

