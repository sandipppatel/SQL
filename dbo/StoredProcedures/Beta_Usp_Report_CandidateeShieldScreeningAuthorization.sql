CREATE PROCEDURE  [Beta_Usp_Report_CandidateeShieldScreeningAuthorization] 
 
/*
--	Author	 : Haresh Kyada
--	Created On : 26/022021
--	Decription : Report summary of Candidatee Shield Screening Authorization...
 */
@PageNo          INT      = 1,
@PageSize        INT      = 20,
@StartDate       DATETIME = NULL, --'2017-05-04 00:00:00.000'
@EndDate         DATETIME = NULL, -- '2017-05-05 00:00:00.000'
@CompanyID TINYINT=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @firstRecord INT;
			 
             IF @PageSize IS NULL
                 SET @PageSize = 20;
             SET @firstRecord = (@pageNo - 1) * @pageSize;
             IF @StartDate IS NULL
                 BEGIN
                     SET @StartDate = DATEADD(month, -6, GETDATE());
                 END;
             IF @EndDate IS NULL
                 BEGIN
                     SET @EndDate = GETDATE();
                 END;
					
			SELECT CSSA.CandidateID
				,CSSA.SelectionID
				,RM.RequirementCode
				,RM.RequirementID
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
            FROM CandidateeShieldScreeningAuthorization CSSA WITH (NOLOCK)
				INNER JOIN Selection AS S WITH (NOLOCK) ON S.SelectionID=CSSA.SelectionID
                INNER JOIN RequirementMaster RM WITH (NOLOCK) ON s.RequirementID = RM.RequirementID
                INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
			WHERE CAST( cssa.CreatedDate AS DATE)  BETWEEN @StartDate AND @EndDate            
			ORDER BY RM.RequirementID DESC
            OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY; --Option(Recompile);
			SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF(@@ERROR <> 0)
                 BEGIN
                     EXEC uspErrorHandling;
                 END;
         END CATCH;
     END;

GO

