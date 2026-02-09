CREATE PROCEDURE  [USP_AI_GetAll_CandidatePastEmployementDetails]
--=============================================
--Author        : Sunil Jadhav
--Create date    : 09-08-2023
--Description    : Get All Candidate Past Employement Details
--=============================================
--DECLARE
@PageNo                  INT           = 1,
@PageSize                INT           = 100000
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

 

             DECLARE @FirstRec INT, @SCNT INT= 1; --, @IsVetsRequirementUser bit = 0    
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;

 

           SELECT CandidatePastEmploymentID, 
                   PastEmploymentDescription 
           FROM candidatepastemployment with(nolock) 
           WHERE  pastemploymentdescription is not null and  pastemploymentdescription != '' and skillsid is null
           ORDER BY candidatepastemploymentID ASC
           OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
                  OPTION (MAXRECURSION 0)

 

          SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;

 

         END CATCH;
     END;

GO

