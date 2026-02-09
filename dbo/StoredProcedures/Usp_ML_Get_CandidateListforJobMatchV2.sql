

CREATE PROCEDURE [dbo].[Usp_ML_Get_CandidateListforJobMatchV2]   
-- =============================================   
-- Author: Namira Mujawar 
-- Create date: 15/05/2025  
-- Description: Get latest Candidate List for alter notification mail of job matched.   
-- EXEC Usp_ML_Get_CandidateListforJobMatchV2   
-- ============================================= 
--| Sr. No. | Changed By     | Changed Date  | Description  
--| 1       | Sunil Jadhav   | 19-June-2025  | Added Skills In Keyword CAB --11581 
--  2       |Sunil Jadhav    |31 Dec 2025    |CAB 12292  Added  Frequency,Job Alrt CreatedDate 
-- ============================================= 
AS   
     BEGIN   
         BEGIN TRY   
             SET NOCOUNT ON;   

     IF EXISTS(Select 1 from [dbo].[CandidateJobAlert] JAM WITH(NOLOCK)  ) 
   
        BEGIN   
   

	Select  JAM.[CandidateJobAlertID],Email, 	 
	   CONCAT(Keyword,',', STUFF((SELECT ', ' + sm.SkillName          
                                   FROM SkillMaster SM WITH (NOLOCK)          
                                   INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID          
                                   INNER jOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SDPL.SkillDetailID=SD.SkillDetailID          
                                   INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID          
                                   INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID          
                                   WHERE CR.CandidateID = JAM.CandidateID           
                                   ORDER BY SDPL.PriorityLevel DESC               
                                   FOR XML Path('')          
                                 ), 1, 1, '')) AS Keyword,
								 CJAF.Frequency,  
                    JAT.CreatedDate 
              FROM [dbo].[CandidateJobAlert] JAM WITH(NOLOCK)
		        OUTER APPLY  
					   (  
						SELECT TOP 1   
							JATX.CandidateJobAlertID,   
							JATX.CreatedDate  
						FROM JobAlertTxn JATX WITH(NOLOCK)  
						WHERE JATX.CandidateJobAlertID = JAM.CandidateJobAlertID  
						ORDER BY JATX.CreatedDate DESC  
					) JAT  
					LEFT JOIN CandidateJobAlertFrequencyTxn CJAF WITH(NOLOCK)    
						ON CJAF.CandidateJobAlertID = JAM.CandidateJobAlertID
						ORDER BY JAM.CandidateJobAlertID DESC
            END   
        ELSE   
        BEGIN   
        SELECT null [CandidateJobAlertID], null Email, null Keyword ,NULL AS Frequency, NULL CreatedDate--, null ZIPCode   
        END   
             SET NOCOUNT OFF;   
         END TRY   
         BEGIN CATCH   
             EXEC dbo.uspErrorHandling;   
         END CATCH;   
     END;

GO

