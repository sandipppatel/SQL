


CREATE PROCEDURE [Usp_IU_AI_RequirementEducation]
	-- =============================================
	-- Author       : Sunil Jadhav
	-- Create date	: 09-Jan-2023
	-- Description	: Insert or update RequirementEducation for individual 
	--Parameters	: Exec [Usp_IU_AI_RequirementEducation] 
	-- =============================================
--DECLARE 
	@RequirementID     INT            =  0,  
	@UserID            INT            =  0,
	@Degree            Varchar (250)  = NULL,     
	@DegreeName        Varchar (250)  = NULL,     
	@DegreeAbbrv       Varchar (250)  = NULL,
	@DegreeCategory    Varchar  (250)  = NULL     
   	
AS  
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF  @Degree != '' OR  @DegreeName != '' OR  @DegreeAbbrv != ''
		BEGIN 
		IF @Degree = '' SET @Degree =NULL
		IF  @DegreeName = '' SET @DegreeName =NULL
		IF  @DegreeAbbrv = '' SET @DegreeAbbrv =NULL
		--select 'step 1 '
			IF EXISTS (SELECT 1 FROM RequirementMaster WITH (NOLOCK) WHERE RequirementID = @RequirementID )
			BEGIN
			 --select 'step 2 ' 
			    IF NOT EXISTS (SELECT 1 FROM RequirementEducation WITH (NOLOCK) WHERE RequirementID = @RequirementID)
			        BEGIN
				        INSERT INTO [dbo].RequirementEducation (
				             RequirementID     
				        	,UserID          
				        	,ModifiedBy        
				        	,Degree            
				        	,DegreeName        
				        	,DegreeAbbrv 
							,DegreeCategory      
				        	,CreatedDate       
				        	,ModifiedDate      
				        	)
				        VALUES (
				        	@RequirementID
				        	,@UserID 
				        	,@UserID 
				        	,@Degree
				        	,@DegreeName
				        	,@DegreeAbbrv
							,@DegreeCategory
				        	,GETDATE()
				        	,GETDATE()
				        	)	
			         END	
				 ELSE 
				    IF EXISTS (SELECT 1 FROM RequirementEducation WITH (NOLOCK) WHERE RequirementID = @RequirementID)
				     BEGIN 
				   
				          UPDATE [dbo].[RequirementEducation]
					      SET ModifiedBy   = @UserID,
					          Degree       = @Degree,
					  	      DegreeName   = @DegreeName,
					  	      DegreeAbbrv  = @DegreeAbbrv,
							  DegreeCategory = @DegreeCategory,
				              ModifiedDate = GETDATE()
					      WHERE RequirementID = @RequirementID

				     END 
		         
              END 
     END
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling	
	END CATCH;
END

GO

