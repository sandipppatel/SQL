

CREATE PROCEDURE [dbo].[USP_AI_Get_Latest_Unprocessed_Resumes]
-- =============================================
-- Author       : Kushal K P
-- Create Date  : 10-09-2025
-- Description  : Returns the latest resume per candidate (by highest ResumeID) for candidates
--                who do NOT have a DisplayCandidateResume and are NOT present in AIDataLake
--                CandidateInformationMetaData (i.e., not yet AI-parsed).
-- Usage        : EXEC [dbo].[USP_AI_Get_Latest_Unprocessed_Resumes] @Top = 100
-- =============================================
-- Change History
-- Sr,No  Name             Date         CAB ID/Reason         Changes
-- 1      Kushal K P      10/09/2025    Initial               Initial creation
-- 2      Sunil Jadhav    15/09/2025    Initial               Added logic to avoid recuring Candidates 
-- =============================================
    @Top INT = 100
AS
BEGIN
    BEGIN TRY
        -- Prevent extra result sets from being returned
        SET NOCOUNT ON;

		CREATE TABLE #TempCandidates 
		      (ID INT ,
		       CandidateID INT ,
               CompanyID INT ,
               FileContent VARBinary (MAX),
               FileName VARCHAR (300),
               FileExtension VARCHAR (10)
			   )
        ;WITH LatestResumes AS
        (
            SELECT
                sr.CandidateID,
                sr.FileContent,
                sr.FileName,
                sr.FileExtension,
                sr.ResumeID,
                ROW_NUMBER() OVER (PARTITION BY sr.CandidateID ORDER BY sr.ResumeID DESC) AS rn
            FROM talentarbor.dbo.SubmissionResume sr WITH (NOLOCK)
        )
		INSERT INTO #TempCandidates(CandidateID,CompanyID,FileContent,FileName,FileExtension)
        SELECT TOP (@Top)
               lr.CandidateID,
               cm.CompanyID,
               lr.FileContent,
               lr.FileName,
               lr.FileExtension
        FROM LatestResumes lr
        INNER JOIN talentarbor.dbo.CandidateMaster cm WITH (NOLOCK)
            ON lr.CandidateID = cm.CandidateID
        LEFT JOIN talentarbor.dbo.DisplayCandidateResume cdr WITH (NOLOCK)
            ON lr.CandidateID = cdr.CandidateID
        LEFT JOIN AIDataLake.dbo.CandidateInformationMetaData cim WITH (NOLOCK)
            ON lr.CandidateID = cim.CandidateID
        WHERE lr.rn = 1
          AND cdr.CandidateID IS NULL
          AND cim.CandidateID IS NULL
		  AND NOT EXISTS  (SELECT 1 From CandidateParsedHTMLContentTxn R WITH (NOLOCK) 
		                          WHERE R.CandidateID = cm.CandidateID)
        ORDER BY lr.CandidateID ASC;


	INSERT INTO CandidateParsedHTMLContentTxn (CandidateID,CreatedDate)
	SELECT CandidateID,GETDATE()
	    FROM #TempCandidates


 SELECT CandidateID,CompanyID,FileContent,FileName,FileExtension FROM #TempCandidates


        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END

GO

