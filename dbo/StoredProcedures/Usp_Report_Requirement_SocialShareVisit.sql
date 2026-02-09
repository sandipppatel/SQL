
CREATE PROCEDURE [Usp_Report_Requirement_SocialShareVisit]
/*
Author		: Haresh Kyada
Created On	: 08/03/2017
*/
	@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL	
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		IF @StartDate IS NULL
		BEGIN
			SET @StartDate =DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;
	
		;with reqVisit as (
			select RequirementSocialShareVisitID  FROM RequirementSocialShareVisit
				where VisitDate BETWEEN @StartDate AND @EndDate
			)	
			,reqcount as (SELECT RequirementID,Count(0) as Total
				,COUNT(CASE WHEN ShareWith='LI'
                      THEN 1
                      END) AS 'LinkedIn'
				,COUNT(CASE WHEN ShareWith='FB'
                      THEN 1
                      END) AS 'Facebook'
				,COUNT(CASE when ShareWith='GP'
						THEN 1
                      END)  AS 'GooglePlus'
				,COUNT(CASE WHEN ShareWith='TW'
                      THEN 1
                      END) AS 'Twitter'
				FROM RequirementSocialShareVisit RV with (nolock) 
					inner join reqVisit  
						on reqVisit.RequirementSocialShareVisitID=RV.RequirementSocialShareVisitID
				GROUP BY RV.RequirementID
			)
		
			SELECT Rm.RequirementID,RM.RequirementCode,t.Total,t.Facebook,t.LinkedIn,t.Twitter,t.GooglePlus 
				FROM reqcount t inner join RequirementMaster RM 
					ON rm.RequirementID=t.RequirementID
				ORDER BY RM.RequirementID				
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

