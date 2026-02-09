
CREATE PROCEDURE [Beta_Usp_Get_MediaMasterForTestimonial]
-- =============================================
-- Author: Apeksha Patel
-- Create date	: 25-March-2020
-- Description	:get  Media  by Media master Id; 
-- Parameters	: Exec [Beta_Usp_Get_MediaMasterForTestimonial]80
-- =============================================
@MediaMasterID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT MM.MediaMasterID,
                    MM.MediaStatusID,
                    MM.MediaTypeMasterID,
                    MM.Description,
                    MM.MediaURL,
                    MM.Title,
                    MM.PostedDate,
                    --,(SELECT FORMAT (MM.PostedDate, 'MMMM dd, yyyy')) as PostedDate
                    MTM.MediaType,
                    MSM.MediaStatus,
                    MM.IsTestimonialDisplayOnHomePage,
                    TST.CandidateRepliedWithID,
                    CRW.RepliedWithOtherText AS OriginalDescGivenbyCandidate
             FROM MediaMaster MM WITH (NOLOCK)
                  LEFT JOIN TestimonialsSurveyTxn TST WITH (NOLOCK) ON TST.MediaMasterID = MM.MediaMasterID
                  INNER JOIN MediaTypeMaster MTM WITH (NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
                  INNER JOIN MediaStatusMaster MSM WITH (NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
                  LEFT JOIN CandidateRepliedWith CRW WITH (NOLOCK) ON CRW.CandidateRepliedWithID = TST.CandidateRepliedWithID
             WHERE MM.MediaMasterID = @MediaMasterID;
             --         WHERE (
             --(@MediaMasterID <> 0 AND  MM.MediaMasterID = @MediaMasterID)
             -- OR 
             --(@MediaURL IS NOT NULL AND @MediaURL <> '' AND MediaURL = @MediaURL)
             -- OR 
             --(@MediaURL1 IS NOT NULL AND @MediaURL1 <> '' AND MediaURL = @MediaURL1)
             --OR
             --(@Title IS NOT NULL AND @Title <> '' AND Title = @Title)
             --OR 
             --(@GalleryURL IS NOT NULL AND @GalleryURL <> '' AND EDT.GalleryURL = @GalleryURL)
             --OR 
             --(@GalleryURL1 IS NOT NULL AND @GalleryURL1 <> '' AND EDT.GalleryURL = @GalleryURL1)
             -- )
			 

			 
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

