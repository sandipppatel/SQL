CREATE FUNCTION [dbo].[UDF_GetIfCandidateInfoIsFilledInProspective]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	1 Oct 2020
-- Description:	Check if candidate info : 
--                  1) Work authorization; 2) relocation : yes/no; 3) Distance; 4) Highest Degree; 5) Availability; 6) Willing to travel is 
--                  filled or not when try to move from prospective to ready to submmit
-- =============================================


(
-- Add the parameters for the function here
@CandidateID INT = 0
)
RETURNS BIT
AS
     BEGIN
         -- Declare the return variable here
         DECLARE @Flag BIT= 0;
         -- Add the T-SQL statements to compute the return value here
         IF NOT EXISTS
         (
             SELECT 1
             FROM CandidateMaster CM WITH (NOLOCk)
                  LEFT JOIN CandidateResume CR ON CR.CandidateID = CM.CandidateID
                  LEFT JOIN ResumeEducation RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
             WHERE CM.CandidateId = @CandidateID
         )
             BEGIN
                 SET @Flag = 1;
             END;
         ELSE
         IF NOT EXISTS
         (
             SELECT 1
             FROM CandidateAvailability cav WITH (nolock)
             WHERE cav.CandidateID = @CandidateID
         )
             BEGIN
                 SET @Flag = 1;
             END;
         ELSE
         IF
         (
             SELECT TOP 1 Relocation
             FROM CandidateMaster WITH (NOLOCK)
             WHERE CandidateID = @CandidateID
         ) IS NULL
             BEGIN
                 SET @Flag = 1;
             END;
         ELSE
         IF NOT EXISTS
         (
             SELECT 1
             FROM CandidateTravel ct WITH (nolock)
             WHERE ct.CandidateID = @CandidateID
         )
             BEGIN
                 SET @Flag = 1;
             END;
         ELSE
         IF NOT EXISTS
         (
             SELECT 1
             FROM CandidateVisa cv WITH (nolock)
             WHERE cv.CandidateID = @CandidateID
         )
             BEGIN
                 SET @Flag = 1;
             END;
         ELSE
             BEGIN
                 SET @Flag = 0;
             END;;;;;
         -- Return the result of the function
         RETURN @Flag;
     END;

GO

