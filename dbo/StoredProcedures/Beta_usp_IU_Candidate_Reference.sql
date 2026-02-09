


CREATE PROCEDURE [Beta_usp_IU_Candidate_Reference]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 27/11/2017
	-- Description	: Insert/Update  CandidateReferenece for Candidate
	-- Parameters	:	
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
,@IsFromAPI BIT=0
,@CompanyID TINYINT=NULL

AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0

	IF @IsFromAPI=1
		BEGIN
			select top 1 @CandidateRefID=CandidateRefID from CandidateReference
			where (RefEmail=@RefEmail OR ContactNumber=@ContactNumber )
			AND CandidateID=@CandidateID
		END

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
						 ,CompanyID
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
						  ,@CompanyID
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
							,CompanyID=@CompanyID
					 WHERE CandidateRefID=@CandidateRefID
					SET  @ID=@CandidateRefID
				END			
		END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

