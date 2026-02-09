

CREATE PROCEDURE [Usp_SC_IU_CandidateReference]
-- =============================================
-- Author:		Aravindhan R
-- Create date: 30 May 2022
-- Description: Inserts the candidate 
-- Parameters	:	Exec Usp_SC_IU_CandidateReference  @dtTable
-- =============================================
-- Add the parameters for the stored procedure here	

-- Revised ON 28-Sept-2022 By Aravindhan - Update Script is added
@CandidateID INT = 0,	
@dtTable TT_SC_CandidateReferenceType  READONLY
AS
	BEGIN
		BEGIN TRY
		SET NOCOUNT ON;			
		

		
	DECLARE	@ID int = NULL;
	DECLARE	@CandidateRefID int = NULL;
	DECLARE	@ContactPerson VARCHAR(100) = NULL;
	DECLARE	@ContactNumber VARCHAR(100) = NULL;
	DECLARE	@RefFromCompany VARCHAR(400) = NULL;
	DECLARE	@Designation VARCHAR(100) = NULL;
	DECLARE	@RefEmail VARCHAR(255) = NULL;
	DECLARE	@IsRefChecked BIT = 0;
	DECLARE	@RefTypeID INT =  1;
	DECLARE	  @min INT = 1 ; 
		DECLARE @max INT
		SELECT @max = COUNT(0) FROM @dtTable


		WHILE (@min<=@max)
		BEGIN				
				SELECT
				 	 @ContactPerson=ContactPerson,
					 @RefFromCompany=RefFromCompany,
					 @Designation=Designation, 
					 @ContactNumber=ContactNumber,
					 @RefEmail=RefEmail, 
					 @IsRefChecked=0,
					 @RefTypeID=1 
				from @dtTable
					 WHERE ID = @min			 
											
		SET @CandidateRefID = (SELECT CandidateRefID FROM @dtTable WHERE   ID = @min)	
															              
					IF  NOT EXISTS
					(
						SELECT 1
						FROM CandidateReference WITH (nolock)
						WHERE 
						 CandidateRefID  = @CandidateRefID 
					) 
						BEGIN
							INSERT INTO CandidateReference
							(
						  ContactPerson
						 ,RefFromCompany
						 ,Designation
						 ,ContactNumber						
						 ,RefEmail						 
						 ,IsRefChecked
						 ,RefTypeID						 
						 ,CandidateID                             
							)
							VALUES
							(
							@ContactPerson,
							@RefFromCompany,
							@Designation,                            
							@ContactNumber,
							@RefEmail,
							@IsRefChecked,
							@RefTypeID,
							@CandidateID													                          
							);
						
						
						END 
						ELSE
						BEGIN
						UPDATE CandidateReference SET
						ContactPerson = @ContactPerson
						,RefFromCompany = @RefFromCompany
						 ,Designation = @Designation
						 ,ContactNumber	= @ContactNumber					
						 ,RefEmail = @RefEmail						 
						 ,IsRefChecked = @IsRefChecked
						 ,RefTypeID	= @RefTypeID					 
						 ,CandidateID = @CandidateID						 
						 WHERE 
						 CandidateRefID  = @CandidateRefID 
						END
															           
				SET @min=@min+1		
		END
		SELECT 1;
			
		END TRY
		BEGIN CATCH
			EXEC dbo.uspErrorHandling;
		END CATCH;
	END;

GO

