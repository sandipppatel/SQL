CREATE PROCEDURE [Beta_Usp_Career_GetAll_ConsultantResource]
	-- =============================================
-- Author		: Sweta Rana
-- Create date	: 10/18/2021
-- Description	: Get All Record of dbo.ConsultantResource
--Parameters	: Exec [Beta_Usp_Career_GetAll_ConsultantResource] 1,2
-- =============================================
@ConsultantType INT=0,
@EmploymentType INT=0

	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		DECLARE @URL VARCHAR(100) = NULL

		SELECT @URL = URLName FROM WebSiteUrl WHERE URLID = 9
		SELECT ConsultantResourceID,
			   DisplayName,
			   --@URL+ FileLink + FileName AS FileName ,
			   'Files/Benefits/'+ CASE WHEN ConsultantType=1 THEN 'Internal' ELSE 'External' END +'/'+ ltrim(rtrim(str(Year)))
			   +'/'+CASE WHEN EmploymentType=1 THEN 'Contract' ELSE 'Permanent' END +'/'+FileName
			    as  FileName ,

			   Year as Year
        FROM ConsultantResource WITH(NOLOCK)
		WHERE ConsultantType=@ConsultantType AND EmploymentType=@EmploymentType
		AND IsShowInBenefitsDetails=1
		END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

