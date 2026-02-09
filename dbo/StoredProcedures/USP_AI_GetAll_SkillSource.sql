--Add Before update
-- CREATE NONCLUSTERED INDEX Ix_SkillSource_Source
--ON SkillSource ([Source])

CREATE PROCEDURE [USP_AI_GetAll_SkillSource]

/*
Author		 : Sandip Patel.
Updated On	 : 08 April 2022
Description	 : Fecth all records of SkillSource table.
Parameters	 : EXEC [USP_AI_GetAll_SkillSource] 
DECLARE 
Changes Hostory
SRNo		Updated date		    Updated By			                       Desc
1			18-09-2023		       Sandip Patel.			    Fetching Only Active skill scource records.
2		    5/Oct/2023			   Anugrah Shrivastava			Changed source of SkillSource	to AIDataLake
3)          12 Oct 2023            Sunil Jadhav                 Changed SkillSource table link to AiDataLake Database
4)          26 Nov 2023            Sunil Jadhav                 Updated logic To tunne the performance           to avoid unnessesory reads in where condition
5)		    26/Dec/2023			   Jeevanshu Dua				Updating the SP to include Deleted values because SkillSource is Not updated here

*/
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 
			SELECT [SkillSourceID], 
					[Skills],
					[ProcessedSkill],
					[Source],
					[SkillCategory],
					[SkillAlias],
					[Count]
				FROM [SkillSource] WITH (NOLOCK)
				Where  [Source] not in('RequirementSkill' , 'SkillMaster')
				--AND ISDeleted = 0				
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

