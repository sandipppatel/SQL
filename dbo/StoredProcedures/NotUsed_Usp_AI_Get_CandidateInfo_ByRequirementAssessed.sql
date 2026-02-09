


CREATE PROCEDURE [NotUsed_Usp_AI_Get_CandidateInfo_ByRequirementAssessed]      
-- =============================================      
-- Author     : Sunil Jadhav      
-- Create date: 22/08/2024      
-- Description: Get candidate list based on Requirements assessed       
-- Parameters: Exec[Usp_AI_Get_CandidateInfo_ByRequirementAssessed]@RequirementID =121324, @SourceID=1      
--==============================================      
--DECLARE      
@RequirementID INT          = 0,      
@SourceID      INT          = 1
AS      
BEGIN      
      BEGIN TRY      
        -- SET NOCOUNT ON added to prevent extra result sets from      
        SET NOCOUNT ON;      
   IF OBJECT_ID('tempdb..#Candidates') IS NOT NULL      
    BEGIN      
       DROP TABLE #Candidates;      
    END      
   IF OBJECT_ID('tempdb..#CandidateInformationMetaDatatbl') IS NOT NULL      
       BEGIN      
          DROP TABLE #CandidateInformationMetaDatatbl;      
       END   
   
   CREATE Table #Candidates  (ID INT IDENTITY (1,1),CandidateID INT)    

     CREATE Table #CandidateInformationMetaDatatbl  (ID INT IDENTITY (1,1),CandidateInformationMetaDataID INT)  

IF @SourceID =1      
BEGIN
         INSERT INTO #Candidates         
    SELECT DISTINCT CM.CandidateID  
	FROM TalentArbor.Dbo.CandidateMaster CM WITH (NOLOCK)
		 INNER JOIN TalentArbor.Dbo.CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
         WHERE  Cm.ProfileUpdatedOn >= DATEADD(YEAR, -2, GETDATE()) AND
		  NOT Exists(Select 1 from TalentArbor.Dbo.[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CCT.CandidateID)
		  AND NOT Exists(SELECT 1 FROM TalentArbor.Dbo.CandidateFlag CF WITH (NOLOCK) 
	      WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CCT.CandidateID)
      
      
    BEGIN      
      INSERT INTO #CandidateInformationMetaDatatbl       
           SELECT CandidateInformationMetaDataID       
           FROM  CandidateInformationMetaData  ci WITH(NOLOCK)      
           WHERE EXISTS (SELECT 1  from #Candidates t where t.CandidateID = ci.CandidateID)    
		   AND SourceID=1
 END      
      
--Select * from #CandidateInformationMetaData      
      
      
                      SELECT CandidateID      
                             ,FirstName      
                             ,LastName      
                             ,Location      
                             ,OverallExperience      
                             ,Summary      
       , STUFF((SELECT ', ' + sm.SkillName      
                                     FRom  CandidateSkillsMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                    
                                  ORDER BY SM.SkillsMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') Skills      
        , STUFF((SELECT ', ' + sm.JobTitle      
                                                    FRom  CandidateExperienceMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateExperienceMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') JobTitle      
        , STUFF((SELECT ', ' + sm.CompanyName      
                                                    FRom  CandidateExperienceMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateExperienceMetaDataID DESC           
                                    FOR XML Path('')      
                              ), 1, 1, '') CompanyName             
        , STUFF((SELECT ', ' + sm.Industry      
           FRom  CandidateExperienceMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateExperienceMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') Industry         
        ,STUFF(   (      
                                        SELECT ', ' + CAST(sm.YearsOfExperience AS VARCHAR(10))      
                                        FROM AIDataLake.DBo.CandidateExperienceMetaData SM WITH (NOLOCK)      
                                        WHERE SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID      
                                        ORDER BY SM.CandidateExperienceMetaDataID DESC      
                                        FOR XML PATH('')      
                                    ),       
                                    1,       
                                    2,       
                                    '') AS YearsOfExperience      
      
        , STUFF((SELECT ', ' + sm.DegreeType      
                                                    FRom  CandidateEducationMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateEducationMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') DegreeType       
        , STUFF((SELECT ', ' + sm.Specialisation      
                                                    FRom  CandidateEducationMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateEducationMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') Specialisation       
      
        , STUFF((SELECT ', ' + sm.CertificationName      
                                                    FRom  CandidateCertificationMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateCertificationMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') CertificationName       
      
        , STUFF((SELECT ', ' + sm.ProjectTitle      
                                                    FRom  CandidateProjectsMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateProjectID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') ProjectTitle      
        , STUFF((SELECT ', ' + sm.Description      
                                                    FRom  CandidateProjectsMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateProjectID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') Description              
                                                        
                      FROM  CandidateInformationMetaData CM WITH (NOLOCK)      
						INNER JOIN #CandidateInformationMetaDatatbl CIMD WITH (NOLOCK) ON Cm.CandidateInformationMetaDataID=CIMD.CandidateInformationMetaDataID      
      
END 
ELSE 
IF @SourceID =2
BEGIN
         INSERT INTO #Candidates         
    SELECT DISTINCT CM.CandidateID  
	FROM SourceAbled.DBO.CandidateMaster CM WITH (NOLOCK)
		 INNER JOIN SourceAbled.DBO.CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
         WHERE  Cm.ProfileUpdatedOn >= DATEADD(YEAR, -2, GETDATE()) AND
		  NOT Exists(Select 1 from SourceAbled.DBO.[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CCT.CandidateID)
		  AND NOT Exists(SELECT 1 FROM SourceAbled.DBO.CandidateFlag CF WITH (NOLOCK) 
	      WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CCT.CandidateID)
      
      
    BEGIN      
      INSERT INTO #CandidateInformationMetaDatatbl       
           SELECT CandidateInformationMetaDataID       
           FROM  CandidateInformationMetaData  ci WITH(NOLOCK)      
           WHERE EXISTS (SELECT 1  from #Candidates t where t.CandidateID = ci.CandidateID)    
		   AND SourceID=2
 END      
      
--Select * from #CandidateInformationMetaData      
      
      
                      SELECT CandidateID      
                             ,FirstName      
                             ,LastName      
                             ,Location      
                             ,OverallExperience      
                             ,Summary      
       , STUFF((SELECT ', ' + sm.SkillName      
                                     FRom  CandidateSkillsMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                    
                                  ORDER BY SM.SkillsMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') Skills      
        , STUFF((SELECT ', ' + sm.JobTitle      
                                                    FRom  CandidateExperienceMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateExperienceMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') JobTitle      
        , STUFF((SELECT ', ' + sm.CompanyName      
                                                    FRom  CandidateExperienceMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateExperienceMetaDataID DESC           
                                    FOR XML Path('')      
                              ), 1, 1, '') CompanyName             
        , STUFF((SELECT ', ' + sm.Industry      
           FRom  CandidateExperienceMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateExperienceMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') Industry         
        ,STUFF(   (      
                                        SELECT ', ' + CAST(sm.YearsOfExperience AS VARCHAR(10))      
                                        FROM AIDataLake.DBo.CandidateExperienceMetaData SM WITH (NOLOCK)      
                                        WHERE SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID      
                                        ORDER BY SM.CandidateExperienceMetaDataID DESC      
                                        FOR XML PATH('')      
                                    ),       
                                    1,       
                                    2,       
                                    '') AS YearsOfExperience      
      
        , STUFF((SELECT ', ' + sm.DegreeType      
                                                    FRom  CandidateEducationMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateEducationMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') DegreeType       
        , STUFF((SELECT ', ' + sm.Specialisation      
                                                    FRom  CandidateEducationMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateEducationMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') Specialisation       
      
        , STUFF((SELECT ', ' + sm.CertificationName      
                                                    FRom  CandidateCertificationMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateCertificationMetaDataID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') CertificationName       
      
        , STUFF((SELECT ', ' + sm.ProjectTitle      
                                                    FRom  CandidateProjectsMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateProjectID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') ProjectTitle      
        , STUFF((SELECT ', ' + sm.Description      
                                                    FRom  CandidateProjectsMetaData SM WITH (NOLOCK)       
                                     WHERE  SM.CandidateInformationMetaDataID = CIMD.CandidateInformationMetaDataID                       
                                  ORDER BY SM.CandidateProjectID DESC           
                                    FOR XML Path('')      
                                    ), 1, 1, '') Description              
                                                        
                      FROM  CandidateInformationMetaData CM WITH (NOLOCK)      
       INNER JOIN #CandidateInformationMetaDatatbl CIMD WITH (NOLOCK) ON Cm.CandidateInformationMetaDataID=CIMD.CandidateInformationMetaDataID      

END
      
      
SET NOCOUNT OFF;      
    END TRY      
      BEGIN CATCH      
        EXEC dbo.uspErrorHandling      
      END CATCH;      
END

GO

