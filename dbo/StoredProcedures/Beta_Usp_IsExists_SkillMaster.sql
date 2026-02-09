
CREATE PROCEDURE [Beta_Usp_IsExists_SkillMaster] 
/*
Author		:	Drashti Patel
Created ON.	:	20th Nov 2020
Description :	check whether Skill Name exist at SkillSource
Parameter	:	EXEC[Beta_Usp_IsExists_SkillMaster] 1,'Test tempate1'
*/

@SkillID   INT          = 0,
@SkillName VARCHAR(100) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@SkillName <> ''
                AND @SkillName IS NOT NULL)
                 BEGIN
                     SELECT ISNULL(
                                  (
                                      SELECT SkillID
                                      FROM SkillMaster SM WITH (NOLOCK)
                                      WHERE SkillName = @SkillName
                                            AND ((@SkillID <> 0
                                                  AND SkillID <> @SkillID)
                                                 OR (@SkillID = 0
                                                     AND 1 = 1))
                                  ), 0);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

