CREATE PROCEDURE [usp_IU_CandidateReference]
-- =============================================
-- Author		: Nikita
-- Create date	: 07-1-2016
-- Description	: Insert/update/delete/Get CandidateReference -fro iud- will return list of CandidateReferenece for Candidate
-- Parameters	:	
/*
EXEC	 [dbo].[usp_IU_CandidateReference]
		@CandidateRefID = 1,
		@ContactPerson = N'Sharon Lipscomb',
		@RefFromCompany = N'Bloomfield College',
		@Designation = N'Director',
		@ContactNumber = N'973-338-5118',
		@ExtensionNumber = NULL,
		@RefEmail = N'sharonlipscomb@hotmail.com',
		@YearsKnown = 0.00,
		@IsRefChecked = 0,
		@RefTypeID = 2,
		@RefNotes = NULL,
		@CandidateID = 6960,
		@Flag =1

EXEC	 [dbo].[usp_IU_CandidateReference]
@CandidateRefID = 1,
@Flag =3
*/
-- =============================================
-- Add the parameters for the stored procedure here		
	   @CandidateRefID INT=0
	   ,@ContactPerson VARCHAR(100)=null
	   ,@RefFromCompany VARCHAR(400)=null
	   ,@Designation VARCHAR(100)=null
	   ,@ContactNumber VARCHAR(15)=null
	   ,@ExtensionNumber VARCHAR(6)=null
	   ,@RefEmail VARCHAR(255)=null
	   ,@YearsKnown NUMERIC=null
	   ,@IsRefChecked BIT=0
	   ,@RefTypeID INT=0
	   ,@RefNotes VARCHAR(100)=null
	   ,@CandidateID INT=0

AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0
	IF(@CandidateID<>0 and @RefTypeID<>0)
		BEGIN
			--add [CandidateReference] for new reference
			IF (@CandidateRefID=0 
				OR NOT EXISTS (SELECT 1 FROM CandidateReference WITH (NOLOCK) WHERE CandidateRefID= @CandidateRefID))
				BEGIN		
					INSERT INTO [dbo].[CandidateReference]
						( 
						  ContactPerson
						 ,RefFromCompany
						 ,Designation
						 ,ContactNumber
						 ,ExtensionNumber
						 ,RefEmail
						 ,YearsKnown
						 ,IsRefChecked
						 ,RefTypeID
						 ,RefNotes
						 ,CandidateID
						)  
					VALUES 
						(            
						   RTRIM(LTRIM(@ContactPerson))
						  ,RTRIM(LTRIM(@RefFromCompany))
						  ,RTRIM(LTRIM(@Designation))
						  ,@ContactNumber
						  ,@ExtensionNumber
						  ,RTRIM(LTRIM(LOWER(@RefEmail)))
						  ,@YearsKnown
						  ,@IsRefChecked
						  ,@RefTypeID
						  ,@RefNotes
						  ,@CandidateID
						) 
					SET  @ID = IDENT_CURRENT('CANDIDATEREFERENCE')
				END
			ELSE
				--UPDATE [CANDIDATEREFERENCE] 
				BEGIN					
					UPDATE [dbo].[CandidateReference] SET 
									ContactPerson =RTRIM(LTRIM(@ContactPerson))
									,RefFromCompany=RTRIM(LTRIM(@RefFromCompany))
									,Designation=RTRIM(LTRIM(@Designation))
									,ContactNumber=@ContactNumber
									,ExtensionNumber=@ExtensionNumber
									,RefEmail=RTRIM(LTRIM(LOWER(@RefEmail)))
									,YearsKnown=@YearsKnown
									,IsRefChecked=@IsRefChecked
									,RefTypeID=@RefTypeID
									,RefNotes=@RefNotes
									,CandidateID=@CandidateID
					 WHERE CandidateRefID=@CandidateRefID
					SET  @ID=@CandidateRefID
				END
			EXEC dbo.[usp_Get_CandidateReference]  @CandidateID 
		END

	--delete [CandidateReference]
	ELSE IF(@CandidateRefID<>0)
	BEGIN
		SELECT @CandidateID=Candidateid FROM [CandidateReference] WITH(NOLOCK)  WHERE CandidateRefID=@CandidateRefID
	   IF(@CandidateID<>0)
		BEGIN	
			DELETE [dbo].[CandidateReference]  WHERE CandidateRefID=@CandidateRefID
			SET  @ID=@CandidateRefID
			
			EXEC dbo.[usp_Get_CandidateReference]  @CandidateID 
		END
	
	END
	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

