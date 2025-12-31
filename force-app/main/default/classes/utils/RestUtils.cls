public with sharing class RestUtils {
    public static final Type TYPE { get { return new Type(); } }

    public class Type {
        public String POST_METHOD { get { return 'POST';}}
        public String PATCH_METHOD { get { return 'PATCH';}}
        public String DELETE_METHOD { get { return 'DELETE';}}
    }
}