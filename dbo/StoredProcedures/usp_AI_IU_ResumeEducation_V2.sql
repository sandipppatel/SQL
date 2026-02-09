CREATE PROCEDURE [dbo].[usp_AI_IU_ResumeEducation_V2]  
-- =============================================  
-- Author       : Sunil Jadhav  
-- Create date  : 24-01-2025  
-- Description  : Insert/update ResumeEducation  
/*  
--Change History  
--Sr,No   Name           Date            CAB ID/Reason                         Changes    
--1       Kushal K P     18-04-2025      Mapping both Jobseeker and TA        Added logic to insert education details into CandidateEducationTxn table along with ResumeEducation  
--2       Sunil Jadhav   07-July-2025    Added DateTime in Passing Year  
--3       Kushal K P     22-Sept-2025    Accept PassingYear as DATETIME in TVP; store YEAR in ResumeEducation; keep full DATETIME in CandidateEducationTxn.EndDate
--4       Kushal K P     25-Oct-2025     If StartDate equals EndDate, set StartDate to NULL in CandidateEducationTxn
*/  
-- =============================================  
    @CandidateID INT = 0,
    @ResumeEducation ResumeEducationType READONLY    
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
 
        DECLARE @ResumeID INT = 0;  
 
        IF (@ResumeID = 0)  
        BEGIN  
            SELECT @ResumeID = ResumeID  
            FROM CandidateResume WITH (NOLOCK)  
            WHERE CandidateID = @CandidateID;  
        END  
   
        IF (@ResumeID <> 0)  
        BEGIN  
            /* ========== INSERT INTO ResumeEducation ========== */
            INSERT INTO [dbo].[ResumeEducation]  
            (    
                  DegreeName  
                , InstitutionName  
                , EducationDetails  
                , PassingYear              -- SMALLINT (store only the year)
                , IsGraduate  
                , Major  
                , Minor  
                , ResumeID  
                , Address1  
                , ZIPCodeID  
                , DegreeAbrreviation    
                , DegreeType            
                , Grade                
                , StartDate            
            )    
            SELECT  
                  E.DegreeType  
                , E.InstitutionName  
                , E.Specialization  
                , CAST(
                      CASE
                          WHEN TRY_CONVERT(datetime, E.PassingYear) IS NOT NULL
                               THEN YEAR(TRY_CONVERT(datetime, E.PassingYear))
                          WHEN ISNUMERIC(E.PassingYear) = 1
                               AND TRY_CONVERT(INT, E.PassingYear) BETWEEN 1900 AND 9999
                               THEN TRY_CONVERT(INT, E.PassingYear)
                          ELSE NULL
                      END
                  AS SMALLINT) AS PassingYear
                , E.IsGraduate  
                , NULL  
                , NULL  
                , @ResumeID  
                , NULL  
                , NULL  
                , NULL  
                , NULL          
                , NULL                
                , E.StartDate            
            FROM @ResumeEducation E  
            WHERE NOT EXISTS  
            (  
                SELECT 1  
                FROM [dbo].[ResumeEducation] RE2  
                WHERE RE2.ResumeID = @ResumeID  
                  AND RE2.DegreeName = E.DegreeType  
                  AND RE2.EducationDetails = E.Specialization  
            );    
                     
            /* ========== INSERT INTO CandidateEducationTxn ========== */
            INSERT INTO [dbo].[CandidateEducationTxn]  
            (    
                  CandidateID  
                , SchoolName  
                , DegreeName  
                , AreaOfStudy  
                , Description  
                , StartDate  
                , EndDate  
                , Address  
                , LinkID  
            )    
            SELECT
                  @CandidateID  
                , E.InstitutionName  
                , E.DegreeType  
                , E.Specialization  
                , NULL AS Description
                , CASE
                      -- If StartDate equals EndDate, set StartDate to NULL
                      WHEN E.StartDate IS NOT NULL 
                           AND COALESCE(
                                   TRY_CONVERT(datetime, E.PassingYear),
                                   CASE  
                                       WHEN ISNUMERIC(E.PassingYear) = 1
                                            AND TRY_CONVERT(INT, E.PassingYear) BETWEEN 1900 AND 9999
                                            THEN DATEFROMPARTS(TRY_CONVERT(INT, E.PassingYear), 1, 1)
                                       ELSE NULL
                                   END
                               ) IS NOT NULL
                           AND CAST(E.StartDate AS DATE) = CAST(
                                   COALESCE(
                                       TRY_CONVERT(datetime, E.PassingYear),
                                       CASE  
                                           WHEN ISNUMERIC(E.PassingYear) = 1
                                                AND TRY_CONVERT(INT, E.PassingYear) BETWEEN 1900 AND 9999
                                                THEN DATEFROMPARTS(TRY_CONVERT(INT, E.PassingYear), 1, 1)
                                           ELSE NULL
                                       END
                                   ) AS DATE
                               )
                      THEN NULL
                      ELSE E.StartDate
                  END AS StartDate
                , COALESCE(
                      TRY_CONVERT(datetime, E.PassingYear),
                      CASE  
                          WHEN ISNUMERIC(E.PassingYear) = 1
                               AND TRY_CONVERT(INT, E.PassingYear) BETWEEN 1900 AND 9999
                               THEN DATEFROMPARTS(TRY_CONVERT(INT, E.PassingYear), 1, 1)
                          ELSE NULL
                      END
                  ) AS EndDate
                , NULL AS Address
                , NULL AS LinkID
            FROM @ResumeEducation E  
            WHERE NOT EXISTS
            (
                SELECT 1  
                FROM [dbo].[CandidateEducationTxn] RE2  
                WHERE RE2.CandidateID = @CandidateID  
                  AND RE2.DegreeName  = E.DegreeType  
                  AND RE2.AreaOfStudy = E.Specialization  
            );  
        END  
    END TRY          
    BEGIN CATCH  
        EXEC dbo.uspErrorHandling;    
    END CATCH;  
END

GO

