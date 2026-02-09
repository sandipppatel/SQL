

CREATE PROCEDURE [Usp_Report_CandidateSurveySummary]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 28-03-2017
	-- Description	: Get summary of candidate completed survey. 
	-- Parameters	: Exec [usp_Report_CandidateSurveySummary]  1,20
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@UserID INT = 0 
	,@flag INT  = 0
	--,@SearchString VARCHAR(500) = NULL
	--,@OrderBy VARCHAR(50) = 'ClientMaturityID'
	--,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ClientMaturity
		END

		DECLARE @firstRecord INT, @ActionTaken INT  = 0 

		SET @firstRecord = (@pageNo - 1) * @pageSize

		 

	   IF @flag = 1
		  BEGIN 
			 SET @ActionTaken = 3
		  END
	   ELSE IF @flag = 2
		  BEGIN 
			 SET @ActionTaken = 5
		  END
	   ELSE IF @flag = 3
		  BEGIN 
			 SET @ActionTaken = 7
		  END
	   ELSE 
		  BEGIN 
			 SET @ActionTaken = 0
		  END


			 
	   IF OBJECT_ID('tempdb..#TSURVEY') IS NOT NULL
		  BEGIN
			 DROP TABLE #TSURVEY
		  END

		  SELECT   distinct  CLM.ClientName, 
				    RM.RequirementID, 
				    RM.RequirementCode, 
				    CM.CandidateID,
				    CONCAT(CM.FirstName ,' ', CM.LastName) AS CandidateName, 
				    MS.ActionTaken,
				    CASE WHEN MS.ActionTaken = 3 THEN  CAST(MS.ActionTakenDate AS DATE) END AS CreatedDate, 
				    RR.BillRateFromClient, 
				    RR.PayRateToCandidate, 
                    RR.PayRateTypeID, 
				    UM.UserID,
				    UM.DisplayUserName AS UserName
					 
				    INTO #TSURVEY
		  FROM            dbo.CandidateRepliedWith AS CRW WITH(NOLOCK) INNER JOIN
                         dbo.CandidateMaster AS CM WITH(NOLOCK) ON CRW.CandidateID = CM.CandidateID INNER JOIN
                         dbo.Selection AS S WITH(NOLOCK) ON CM.CandidateID = S.CandidateID INNER JOIN
                         dbo.MultipleSelection AS MS WITH(NOLOCK) ON S.SelectionID = MS.SelectionID INNER JOIN
                         dbo.UserMaster AS UM WITH(NOLOCK) ON CRW.UserID = UM.UserID INNER JOIN
                         dbo.RequirementMaster AS RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID INNER JOIN
                         dbo.ClientMaster AS CLM WITH(NOLOCK) ON RM.ClientID = CLM.ClientID LEFT JOIN
                         dbo.RequirementRate AS RR WITH(NOLOCK) ON RM.RequirementID = RR.RequirementID LEFT JOIN
                         dbo.RoleMaster AS RLM WITH(NOLOCK) ON UM.RoleID = RLM.RoleID
			 WHERE (((@ActionTaken = 0) AND 1=1) OR ((@ActionTaken > 0) AND
				    MS.ActionTaken IN (3,5,7) ))
				AND RM.RequirementCode NOT LIKE '%test%'
			 AND (((@USERID IS NULL OR @USERID = 0) AND 1 = 1)
							 OR 
							((@USERID IS NOT NULL AND @USERID > 0) AND CRW.UserID = @USERID))
			 Order by rm.Requirementid


		  SELECT DISTINCT UserID, 
				    UserName, 
				    ClientName, 
				    RequirementID, 
				    RequirementCode, 
				    CandidateID, 
				    CandidateName, 
				    BillRateFromClient, 
				    PayRateToCandidate, 
				    PayRateTypeID, 
				    CreatedDate,
				    COUNT(0) Over() as  TotalCount  
			 FROM #TSURVEY WHERE CreatedDate IS NOT NULL  

			 ORDER BY  CreatedDate DESC
			 --AND RM.RequirementID = 33766

			 --SELECT * FROM dbo.CandidateRepliedWith AS CRW WITH(NOLOCK)  WHERE CandidateID = 965122

			 --ORDER BY CRW.CandidateRepliedWithID DESC
 			-- Offset @firstRecord rows

		--FETCH NEXT @pageSize rows ONLY
		--OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END;

GO

