CREATE PROCEDURE [USP_IU_AICandidateEducationInfo]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 23-06-2022
-- Description : Insert/update Candidate ResumeInfo for AI team 
-- =============================================
--DECLARE

@CandidateID        INT          =0, 
--Education info--
@Degree             VARCHAR (255) =Null,
@InstituteName      VARCHAR (255) =Null,
@Location           VARCHAR (255) =Null,
@DegreeAbrreviation VARCHAR (255) =Null,
@DegreeType         VARCHAR (255) =Null,
@Grade              NVARCHAR (50) =Null,
@StartDate          VARCHAR(20)   =Null,
@EndDate            VARCHAR(20)   =Null
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;


   IF EXISTS(select CandidateID from CandidateMaster with (nolock) where CandidateID=@CandidateID)
        BEGIN 
             	INSERT INTO AICandidateEducationDetails(
             	                                       CandidateID ,       
             										   Degree  ,           
             										   InstituteName ,     
             										   Location,           
             										   DegreeAbrreviation ,
             										   DegreeType ,        
             										   Grade  ,            
             										   StartDate ,         
             										   EndDate            
             										   )
             									VALUES ( @CandidateID,
             									        @Degree,             
             											@InstituteName,      
             											@Location  ,         
             											@DegreeAbrreviation, 
             											@DegreeType  ,       
             											@Grade  ,            
             											@StartDate ,         
             											@EndDate            
             											)
	           
			   
			   
        END

			SELECT @CandidateID
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

