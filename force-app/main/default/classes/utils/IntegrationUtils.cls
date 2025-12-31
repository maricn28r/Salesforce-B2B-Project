public with sharing class IntegrationUtils {
    public static final Type TYPE { get {return new Type();} }

    public class Type {
        public String STATUS_NEW { get {return 'New';} }
        public String STATUS_INTEGRATED { get {return 'Integrated';} }
        public String STATUS_ERROR { get {return 'Error';} }
        public String SYNCHRONIZATION_BATCH_NAME { get {return 'ProductsSynchronizationBatch';} }
    }
}