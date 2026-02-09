


CREATE PROCEDURE [Beta_usp_GetAll_SkillAutoComplete]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	--Description : Retrive the [usp_GetAll_SkillAutoComplete] 
	--Parameters	: Exec usp_GetAll_SkillAutoComplete '.net'
	--They need starting with not contains word.
	-- =============================================
	@CompanyID tinyint=1
	,@SkillName varchar(500)=NULL
AS
BEGIN
	BEGIN TRY
		IF(@SkillName is not null and @SkillName<>'')
			BEGIN
				SELECT TOP 50 SkillID,SkillName 
				FROM SkillMaster WITH (NOLOCK) 
				WHERE CompanyID=@CompanyID 
					AND  SkillName like @SkillName+'%'
				ORDER BY SkillName		
				OPTION (RECOMPILE);
			END
		ELSE
			BEGIN
				SELECT SkillID,SkillName 
				FROM SkillMaster WITH (NOLOCK)
				OPTION (RECOMPILE);
			END			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

