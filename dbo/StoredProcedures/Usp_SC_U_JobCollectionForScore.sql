
CREATE PROCEDURE[Usp_SC_U_JobCollectionForScore]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	21-04-2022
-- Description:	Update Job .
-- exec Usp_SC_U_JobCollectionForScore 6715176,'Developer' , 'Project website ' , '546789','CN US 115201'
-- =============================================
@RequirementID int,
@TalentChannelID int,
@JAI decimal (5,2) = NULL,
@LAI decimal (5,2) = NULL,
@CreatedBy int = NULL,
@ClientID INT = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		BEGIN TRANSACTION;	
		
		  declare @JobCollectionID int = 0;

			    select @JobCollectionID = JobCollectionID 
			    from  JobPostTxn WITH(NOLOCK) 
				where RequirementID =@RequirementID 
				    AND TalentChannelID=@TalentChannelID
				IF @JobCollectionID >0
					BEGIN
						EXEC Usp_SC_IU_JobCollectionScore @JobCollectionID, @JAI,@LAI,@CreatedBy,@ClientID,1
					END

	     SELECT 1;
		COMMIT TRANSACTION;
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
	SELECT 0;
		EXEC dbo.Usperrorhandling;             
	END CATCH;
END;

GO

