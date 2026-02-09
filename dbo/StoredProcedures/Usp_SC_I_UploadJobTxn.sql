
CREATE PROCEDURE[Usp_SC_I_UploadJobTxn]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	19-07-2022
-- Description:	Insert Jobs Via Manual job Upload.
-- exec Usp_SC_I_UploadJobTxn 
-- =============================================
@RequirementId int =0,
@JobcollectionID int = 0,
@TalentChannelID int = 0,
@PostDate datetime,
@CreatedBy int =0
AS
    BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	  insert into JobPostTxn
	      (RequirementID,
	 	  JobcollectionID,
		  TalentChannelID,
		  PostDate,
		  CreatedBy)
	 values
		
		 (@RequirementId,
          @JobcollectionID,
          @TalentChannelID,
          @PostDate,
          @CreatedBy)
		select IDENT_CURRENT('JobPostTxn')	
        SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		SELECT 0;
			EXEC dbo.Usperrorhandling;             
    END CATCH;
    END;

GO

