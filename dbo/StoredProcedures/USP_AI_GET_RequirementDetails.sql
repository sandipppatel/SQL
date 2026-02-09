
CREATE PROCEDURE [USP_AI_GET_RequirementDetails] 
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 22-02-2023
-- Description : Insert/update Candidate ResumeInfo for AI team 
--==============================================
--Change History
--Sr.No         Name               Date              CAB ID/Reason                       Changes 
--1.		Jeevanshu Dua		08/02/2023		Unable to Filter Candidates with Experience Added Logic to Find mean Experience Based upon the BillRate
-- =============================================
--DECLARE
@RequirementID INT --=51651

AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @MinBillRate DECIMAL(18,2),@MaxBillRate DECIMAL(18,2)
	    SELECT @MinBillRate=(BillRateFromClient-5),@MaxBillRate=(BillRateFromClient+5) FROM RequirementRate WITH(NOLOCK)
		WHERE RequirementID=@RequirementID

		DECLARE @MinExp VARCHAR(255),@MaxExp VARCHAR(255)
		SELECT TOP 1 @MinExp=RE.MinimumExperience,@MaxExp= RE.MaximumExperience FROM RequirementExperience RE WITH(NOLOCK) 
		INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=RE.RequirementID
					INNER JOIN RequirementRate RR WITH(NOLOCK) ON RR.Requirementid=RE.RequirementID
					INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
					WHERE RE.MinimumExperience IS NOT NULL AND RE.MaximumExperience IS NOT NULL
					AND RR.BillRateFromClient BETWEEN @MinBillRate AND @MaxBillRate
		ORDER BY RM.RequirementID DESC

		IF @MinExp IS NULL AND @MaxExp IS NULL
		BEGIN
		  SELECT TOP 1 @MinExp=RE.MinimumExperience,@MaxExp= RE.MaximumExperience FROM RequirementExperience RE WITH(NOLOCK) 
		  INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=RE.RequirementID
					INNER JOIN RequirementRate RR WITH(NOLOCK) ON RR.Requirementid=RE.RequirementID
					INNER JOIN RequirementCategoryDetail RCD WITH(NOLOCK) ON RCD.RequirementID=RM.RequirementId
					WHERE RE.MinimumExperience IS NOT NULL AND RE.MaximumExperience IS NOT NULL
					AND RR.BillRateFromClient BETWEEN @MinBillRate AND @MaxBillRate
		ORDER BY RM.RequirementID DESC  
		END
		
				
				SELECT  RM.RequirementID,RM.RequirementJobDescription, VRL.ZIPCode,VRL.CountryID,
				SkillsAddedID,SkillParsedID, JTM.JobTitleText, 
				CASE WHEN RE.MinimumExperience IS NULL THEN @MinExp  ELSE RE.MinimumExperience END AS MinimumExperience ,
				CASE WHEN RE.MaximumExperience IS NULL THEN @MaxExp ELSE RE.MaximumExperience END AS MaximumExperience,
				REE.Degree, Ree.DegreeName, Ree.DegreeAbbrv,Ree.DegreeCategory,IsRemoteLocation 
				,RR1.BillRateFromClient AS BillRate
				--@MinBillRate=(RR1.BillRateFromClient-5)
				FROM RequirementSkills RS With (NOLOCK)
				LEFT OUTER JOIN RequirementMaster RM With (NOLOCK) ON Rm.RequirementID= RS.RequirementID
				LEFT OUTER JOIN JobtitleMaster JTM With (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
				LEFT OUTER JOIN vw_RequirementLocation VRL With (NOLOCK) ON Rm.RequirementID= VRL.RequirementID
				LEFT OUTER JOIN RequirementExperience RE with (NOLOCK) on Rm.RequirementID= RE.RequirementID
				LEFT OUTER JOIN RequirementEducation REE with (NOLOCK) on Rm.RequirementID= REE.RequirementID
				LEFT OUTER JOIN RequirementRate RR1 WITH(NOLOCK) ON RR1.Requirementid=RM.Requirementid
				WHERE RM.RequirementID  = @RequirementID
			 


		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

