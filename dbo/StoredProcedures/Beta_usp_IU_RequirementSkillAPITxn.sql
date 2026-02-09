CREATE PROCEDURE [Beta_usp_IU_RequirementSkillAPITxn]
-- =============================================
-- Author :BHAVESH RABARI
-- Create date	: 19 JANUARY 2023
-- Description	: TO SAVE THE REQUIREMENT API CALL LOGS
/*
	Parameters	: Exec [Beta_usp_IU_RequirementSkillAPITxn] 
*/
-- =============================================
--Update History :-
------------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1                            19-Sept-2023					  Kruti tur                     Added @RecommendationType
------------------------------------------------------------------------------------------------------ 
					@RequirementID int = 0
					,@RequestSentOn datetime =null
					,@RequestReceivedOn datetime =null
					,@Response varchar(max) =''
					,@ResponseCode varchar(max) =''
					,@Request varchar(max)=''
					,@CreatedBy int =0
					,@RecommendationType varchar(100) = ''
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
				DECLARE @ID int=0;
					INSERT INTO [dbo].RequirementSkillAPITxn 
					(
					RequirementID
					,RequestSentOn
					,RequestReceivedOn
					,Response
					,ResponseCode
					,Request
					,CreatedBy
					,CreatedDate
					,RecommendationType
					)
					VALUES (
					@RequirementID
					,@RequestSentOn
					,@RequestReceivedOn
					,@Response
					,@ResponseCode
					,@Request
					,@CreatedBy
					,GETDATE()
					,@RecommendationType
					)

					SET @ID = IDENT_CURRENT('RequirementSkillAPITxn')
					SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

